/*
 when Submission End date is Last 15 days but still not sumbitted/updated the Submission Report Received  Date in the Trail record 
Send custom Notification to Owner.

*/

global class BatchTrialReportreceiveddateNotify implements Database.Batchable<sObject>, Schedulable {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        System.debug('BatchTrialReportreceiveddateNotify: Starting batch execution');
        
        Date fifteenDaysAgo = System.today().addDays(-15);
        System.debug('Calculated date threshold: ' + fifteenDaysAgo);
        
        return Database.getQueryLocator(
            'SELECT Id, Name, OwnerId, 	Report_Received_Date__c,End_Date__c, ' +
            'FROM Trial__c ' +
            'WHERE End_Date__c >= :fifteenDaysAgo ' +
            'AND End_Date__c != null AND Report_Received_Date__c = null'
        );
    }
    
    global void execute(Database.BatchableContext BC, List<Trial__c> scope) {
        System.debug('BatchTrialReportreceiveddateNotify: Processing batch of ' + scope.size() + ' records');
        
        try {
            CustomNotificationType notificationType = [SELECT Id, DeveloperName FROM CustomNotificationType WHERE DeveloperName = '	Trial_Report_Received_Date_Notification'LIMIT 1];
            
            if (notificationType == null) {
                System.debug('Error: Custom notification type "	Trial_Report_Received_Date_Notification" not found');
                return;
            }
            
            System.debug('Found notification type with ID: ' + notificationType.Id);
            
            Integer notificationsSent = 0;
            Integer notificationsFailed = 0;
            
            for (Trial__c trial : scope) {
                try {
                    System.debug('Processing Trial record: ' + trial.Id + ' - ' + trial.Name);
                    
                    Messaging.CustomNotification notification = new Messaging.CustomNotification();
                    notification.setNotificationTypeId(notificationType.Id);
                    notification.setTargetId(trial.Id); 
                    notification.setTitle('Trial Report Received Date Notification');
                    notification.setBody('The Trial End Date was received on ' + trial.End_Date__c.format()+'However,the Report Received Date are still not Updated.Kindly Update');
                    
                    notification.send(new Set<String>{trial.OwnerId});
                    notificationsSent++;
                    System.debug('Successfully sent notification for Trial: ' + trial.Id + ' to owner: ' + trial.OwnerId);
                } catch (Exception e) {
                    notificationsFailed++;
                    System.debug('Error sending notification for Trial ' + trial.Id + ': ' + e.getMessage());
                    System.debug('Stack trace: ' + e.getStackTraceString());
                }
            }
            
            System.debug('Batch processed - Notifications sent: ' + notificationsSent + ', Failed: ' + notificationsFailed);
        } catch (Exception batchException) {
            System.debug('Error in batch execute method: ' + batchException.getMessage());
    
        }
    }
    
    global void finish(Database.BatchableContext BC) {
   
    }
    
    global void execute(SchedulableContext SC) {
        System.debug('Scheduled execution of BatchTrialReportreceiveddateNotify starting');
        Database.executeBatch(new BatchTrialReportreceiveddateNotify(), 200);
    }
}