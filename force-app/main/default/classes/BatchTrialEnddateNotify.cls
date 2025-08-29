/*
when Submission start date is Last 15 days but still not sumbitted/updated the Submission End Date in the Trail record 
Send custom Notification too Owner.

*/

global class BatchTrialEnddateNotify implements Database.Batchable<sObject>, Schedulable {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        System.debug('BatchTrialEnddateNotify: Starting batch execution');
        
        Date fifteenDaysAgo = System.today().addDays(-15);
        System.debug('Calculated date threshold: ' + fifteenDaysAgo);
        
        return Database.getQueryLocator(
            'SELECT Id, Name, OwnerId,End_Date__c, Start_Date__c ' +
            'FROM Trial__c ' +
            'WHERE Start_Date__c >= :fifteenDaysAgo ' +
            'AND Start_Date__c != null AND End_Date__c = null'
        );
    }
    
    global void execute(Database.BatchableContext BC, List<Trial__c> scope) {
        System.debug('BatchTrialEnddateNotify: Processing batch of ' + scope.size() + ' records');
        
        try {
            CustomNotificationType notificationType = [SELECT Id, DeveloperName FROM CustomNotificationType WHERE DeveloperName = '	Trial_Submission_End_Date_Notification'LIMIT 1];
            
            if (notificationType == null) {
                System.debug('Error: Custom notification type "	Trial_Submission_End_Date_Notification" not found');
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
                    notification.setTitle('Trial Submission End Date Notification');
                    notification.setBody('The Trial Start Date was received on ' + trial.Start_Date__c.format()+'However,the End Date are still not Updated.Kindly Update');
                    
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
        System.debug('Scheduled execution of BatchTrialEnddateNotify starting');
        Database.executeBatch(new BatchTrialEnddateNotify(), 200);
    }
}