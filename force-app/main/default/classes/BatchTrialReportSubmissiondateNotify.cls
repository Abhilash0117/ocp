/************************************************************************************************************************************
    Name        :  BatchTrialReportSubmissiondateNotify 
    Description :  when Sample report is received on Last 15 days but still reports not sumbitted/updated
                   Send custom Notification to Owner manager
----------------------------------------------------------------------------------------------------------------------------------
    VERSION		DATE      		AUTHOR            	DETAIL
        1       2025/05/12     	Sai Ms              Initial Developement
**************************************************************************************************************************************/

global class BatchTrialReportSubmissiondateNotify implements Database.Batchable<sObject>, Schedulable {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        System.debug('BatchTrialReportSubmissiondateNotification: Starting batch execution');
        
        Date fifteenDaysAgo = System.today().addDays(-15);
        System.debug('Calculated date threshold: ' + fifteenDaysAgo);
        
        return Database.getQueryLocator(
            'SELECT Id, Name, OwnerId, Report_Submission_Date__c, Report_Received_Date__c ' +
            'FROM Trial__c ' +
            'WHERE Report_Received_Date__c >= :fifteenDaysAgo ' +
            'AND Report_Received_Date__c != null AND Report_Submission_Date__c = null'
        );
    }
    
    global void execute(Database.BatchableContext BC, List<Trial__c> scope) {
        System.debug('BatchTrialReportSubmissiondateNotification: Processing batch of ' + scope.size() + ' records');
        
        try {
            Set<Id> ownerIds = new Set<Id>();
            for (Trial__c trial : scope) {
                ownerIds.add(trial.OwnerId);
            }
            
            Map<Id, User> ownerToUserMap = new Map<Id, User>([
                SELECT Id, ManagerId FROM User WHERE Id IN :ownerIds AND ManagerId != null]);
            
            CustomNotificationType notificationType = [SELECT Id, DeveloperName FROM CustomNotificationType 
                                                    WHERE DeveloperName = 'Trial_Report_Submission_Date_Notification'
                                                    LIMIT 1];
            
            if (notificationType == null) {
                System.debug('Error: Custom notification type "Trial_Report_Submission_Date_Notification" not found');
                return;
            }
            
            System.debug('Found notification type with ID: ' + notificationType.Id);
            
            Integer notificationsSent = 0;
            Integer notificationsFailed = 0;
            
            for (Trial__c trial : scope) {
                try {
                    System.debug('Processing Trial record: ' + trial.Id + ' - ' + trial.Name);
                    
                    User ownerUser = ownerToUserMap.get(trial.OwnerId);
                    if (ownerUser == null || ownerUser.ManagerId == null) {
                        System.debug('No manager found for owner: ' + trial.OwnerId);
                        continue;
                    }
                    
                    Id managerId = ownerUser.ManagerId;
                    
                    Messaging.CustomNotification notification = new Messaging.CustomNotification();
                    notification.setNotificationTypeId(notificationType.Id);
                    notification.setTargetId(trial.Id); 
                    notification.setTitle('Trial Report Submission Reminder');
                    notification.setBody('The report for trial was received on ' + 
                                        trial.Report_Received_Date__c.format() + 
                                        ' but has not been submitted yet. Please follow up with the owner.');
                    
                    // Send to manager instead of owner
                    notification.send(new Set<String>{managerId});
                    notificationsSent++;
                    
                    System.debug('Successfully sent notification for Trial: ' + trial.Id + ' to manager: ' + managerId);
                } catch (Exception e) {
                    notificationsFailed++;
                    System.debug('Error sending notification for Trial ' + trial.Id + ': ' + e.getMessage());
                    System.debug('Stack trace: ' + e.getStackTraceString());
                }
            }
            
            System.debug('Batch processed - Notifications sent: ' + notificationsSent + ', Failed: ' + notificationsFailed);
        } catch (Exception batchException) {
            System.debug('Error in batch execute method: ' + batchException.getMessage());
            System.debug('Stack trace: ' + batchException.getStackTraceString());
        }
    }
    
    global void finish(Database.BatchableContext BC) {
     
    }
    
    global void execute(SchedulableContext SC) {
        System.debug('Scheduled execution of BatchTrialReportSubmissiondateNotification starting');
        Database.executeBatch(new BatchTrialReportSubmissiondateNotify(), 200);
    }
}