/*
 when Sample taken date is Last 15 days but still not sumbitted/updated the Submission Start Date in the Trail record 
Send custom Notification to Owner.

*/
global class BatchTrialstartdateNotify implements Database.Batchable<sObject>, Schedulable {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        System.debug('BatchTrialstartdateNotify: Starting batch execution');
        
        Date fifteenDaysAgo = System.today().addDays(-15);
        System.debug('Calculated date threshold: ' + fifteenDaysAgo);
        
        return Database.getQueryLocator(
            'SELECT Id, Name, OwnerId,Start_Date__c, Sample_Taken_Date__c ' +
            'FROM Trial__c ' +
            'WHERE Sample_Taken_Date__c >= :fifteenDaysAgo ' +
            'AND Sample_Taken_Date__c != null AND Start_Date__c = null'
        );
    }
    
    global void execute(Database.BatchableContext BC, List<Trial__c> scope) {
        System.debug('BatchTrialstartdateNotify: Processing batch of ' + scope.size() + ' records');
        
        try {
            CustomNotificationType notificationType = [SELECT Id, DeveloperName FROM CustomNotificationType WHERE DeveloperName = 'Trail_Submission_Start_Date'LIMIT 1];
            
            if (notificationType == null) {
                System.debug('Error: Custom notification type "Trail_Submission_Start_Date" not found');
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
                    notification.setTitle('Trial Submission Start Date Notification');
                    notification.setBody('The Sample Taken Date was received on ' + trial.Sample_Taken_Date__c.format()+'However,the Start Date are still not Updated.Kindly Update');
                    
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
        System.debug('Scheduled execution of BatchTrialstartdateNotify starting');
        Database.executeBatch(new BatchTrialstartdateNotify(), 200);
    }
}