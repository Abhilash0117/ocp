public with sharing class DataRefreshPublisher {
    @AuraEnabled(cacheable=false)
    public static void publish(String objectType, String recordId) {
        try {
            System.debug('Publishing refresh event for: ' + objectType + ' - ' + recordId);
            
            Data_Refresh_Event__e event = new Data_Refresh_Event__e(
                RecordId__c = recordId,
                Action__c = 'refresh',
                ObjectType__c = objectType  // Make sure this field exists in your event
            );
            
            EventBus.publish(event);
            System.debug('Event published successfully: ' + event);
        } catch(Exception e) {
            System.debug('Error publishing event: ' + e.getMessage());
            throw new AuraHandledException('Error publishing event: ' + e.getMessage());
        }
    }
}