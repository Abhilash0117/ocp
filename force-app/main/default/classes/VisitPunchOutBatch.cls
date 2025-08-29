global class VisitPunchOutBatch implements Database.Batchable<sObject>, Schedulable {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        try {
            Datetime startOfDay = Datetime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0));
            
            String query = 'SELECT Id, Check_Out_Date_Time__c, Check_Out_By__c, Punch_In_Date_Time__c, Punch_Out_Date_Time__c ' +
                'FROM Visit__c ' +
                'WHERE CreatedDate >= :startOfDay ' +
                'AND Punch_In_Date_Time__c != null ' +
                'AND Punch_Out_Date_Time__c = null';
            
            return Database.getQueryLocator(query);
        } catch(Exception e) {
            System.debug('Error In Start Method: ' + e.getMessage());
            return Database.getQueryLocator([SELECT Id FROM Visit__c WHERE Id = null]);
        }
    }
    
    global void execute(Database.BatchableContext BC, List<Visit__c> dvplist) {
        List<Visit__c> recordsToUpdate = new List<Visit__c>();
        try {
            Datetime now = System.now();
            
            for(Visit__c dvp : dvplist) {
                dvp.Punch_Out_Date_Time__c = now;
                dvp.Punch_Out_By__c = 'System';
                recordsToUpdate.add(dvp);
            }
            
            if(!recordsToUpdate.isEmpty()) {
                update recordsToUpdate;
            }
        } catch(Exception e) {
            System.debug('Error in execute method: ' + e.getMessage());            
        }
    }
    
    global void finish(Database.BatchableContext BC) {
    }
    
    // Schedulable method to run this batch daily
    global void execute(SchedulableContext SC) {
        try {
            Database.executeBatch(new VisitPunchOutBatch());
        } catch(Exception e) {
            System.debug('Error in schedulable execute method: ' + e.getMessage());
        }
    }
}