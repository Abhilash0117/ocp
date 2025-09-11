/**
* @description       : 
* @author            : Anurag Raichand
* @last modified on  : 01/sep/25
* @last modified by  : Anurag Raichand
**/
global class UncheckPunchInOutScheduler implements Schedulable {

    global void execute(SchedulableContext sc) {
        List<Farmer__c> farmersToUpdate = [SELECT Id, Punch_In_Done_for_the_Day__c, Punch_Out_Done_for_the_Day__c FROM Farmer__c WHERE Punch_In_Done_for_the_Day__c = TRUE OR Punch_Out_Done_for_the_Day__c = TRUE];
        for(Farmer__c farmer : farmersToUpdate){
            farmer.Punch_In_Done_for_the_Day__c = false;
            farmer.Punch_Out_Done_for_the_Day__c = false;
        }

        if(!farmersToUpdate.isEmpty()){
            update farmersToUpdate;
        }

        List<Account> retailersToUpdate = [SELECT Id, Punch_In_Done_for_the_Day__c, Punch_Out_Done_for_the_Day__c  FROM Account WHERE Punch_In_Done_for_the_Day__c = TRUE OR Punch_Out_Done_for_the_Day__c = TRUE];
        for(Account acc : retailersToUpdate){
            acc.Punch_In_Done_for_the_Day__c = false;
            acc.Punch_Out_Done_for_the_Day__c = false;
        }

        if(!retailersToUpdate.isEmpty()){
            update retailersToUpdate;
        }
    }
}