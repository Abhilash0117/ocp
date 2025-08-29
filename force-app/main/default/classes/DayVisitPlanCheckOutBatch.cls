global class DayVisitPlanCheckOutBatch   implements Database.Batchable<sObject>, Schedulable {
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        try{
            Datetime startOfDay = Datetime.newInstance(Date.today(), Time.newInstance(0, 0, 0, 0));
            
          String query = 'SELECT Id, Check_Out_Date_Time__c, Check_Out_By__c ' +
               'FROM Day_Visit_Plan__c ' +
               'WHERE CreatedDate >= :startOfDay ' +
               'AND Check_Out_Date_Time__c = null ' +
               'AND Check_In_Date_Time__c != null';
            
            return Database.getQueryLocator(query);
        }catch(Exception e){
            system.debug('Error In Start Method'+e.getmessage());
            return Database.getQueryLocator([SELECT Id FROM Day_Visit_Plan__c WHERE Id = null]);
        }
    }
    
    global void execute(Database.BatchableContext BC, List<Day_Visit_Plan__c> dvplist) {
        List<Day_Visit_Plan__c> recordsToUpdate = new List<Day_Visit_Plan__c>();
        try{
            Datetime now = System.now();
            
            for(Day_Visit_Plan__c dvp : dvplist) {
                dvp.Check_Out_Date_Time__c = now;
                dvp.Check_Out_By__c = 'System';
                recordsToUpdate.add(dvp);
            }
            
            if(!recordsToUpdate.isEmpty()) {
                update recordsToUpdate;
            }
            } catch(Exception e){
                System.debug('Error in execute method: ' + e.getMessage());            
            }
        }
    
            
            global void finish(Database.BatchableContext BC) {
                
            }
            
            // Schedulable method to run this batch daily
            global void execute(SchedulableContext SC) {
                try{
                     Database.executeBatch(new DayVisitPlanCheckOutBatch());

                }catch(Exception e){
                     System.debug('Error in schedulable execute method: ' + e.getMessage());

                }
            }
        }