public class PuchInFarmerAndRetailerHandler {

    @AuraEnabled(cacheable=true)
    public static Visit__c getTodayPunchIn(Id recordId, String objectApiName) {
        System.debug('recordId-->'+ recordId);
        System.debug('objectApiName-->'+ objectApiName);
        String parentField = '';
        if(objectApiName == 'Farmer__c') {
            parentField = 'Farmer__c';
        } else if(objectApiName == 'Account') {
            parentField = 'Retailer__c';
        } else {
            return null;
        }

        Date today = Date.today();
        Datetime startOfDay = Datetime.newInstance(today, Time.newInstance(0,0,0,0));
        Datetime endOfDay   = Datetime.newInstance(today, Time.newInstance(23,59,59,999));

        String soql = 'SELECT Id, Punch_In_Date_Time__c ' +
                      'FROM Visit__c ' +
                      'WHERE ' + parentField + ' = \'' + recordId + '\' ' +
                      'AND CreatedById = \'' + UserInfo.getUserId() + '\' ' +
                      'AND Punch_In_Date_Time__c >= ' + startOfDay.formatGmt('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'') + ' ' +
                      'AND Punch_In_Date_Time__c <= ' + endOfDay.formatGmt('yyyy-MM-dd\'T\'HH:mm:ss\'Z\'') + ' ' +
                      'ORDER BY Punch_In_Date_Time__c DESC LIMIT 1';

        System.debug('SOQL => ' + soql);

        List<Visit__c> visits = Database.query(soql);
        return (visits.isEmpty() ? null : visits[0]);
    }

    @AuraEnabled(cacheable=true)
    public static String getObjectApiNameFromId(Id recordId) {
        if (recordId == null) return null;
        return recordId.getSObjectType().getDescribe().getName();
    }
}