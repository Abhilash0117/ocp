/**
* @author   Umesh Dadhaniya
* @date     28-Aug-2025
* @description  Handler class for Retailer(Account) trigger logic.
*/
public class TriggerOnRetailerHandler {
    
    Private static TriggerOnRetailerHandler handlerInstance;
    public static TriggerOnRetailerHandler getInstance(){
        try{
            if(handlerInstance == null){
                handlerInstance = new TriggerOnRetailerHandler();
            }
        }catch(Exception ex){
            System.debug('Error while creating TriggerOnRetailerHandler Instance');
        }
        return handlerInstance;
    }
    
    public void beforInsert(List<Account> newRetailersList){
        System.debug('newRetailersList-->'+ newRetailersList);
        try{
            if(!newRetailersList.isEmpty() && newRetailersList != null){
                Set<Id> userIds = new Set<Id>();
                for(Account retailer : newRetailersList){
                    userIds.add(UserInfo.getUserId());
                }
                
                Date today = Date.today();
                Datetime startOfDay = Datetime.newInstance(today, Time.newInstance(0, 0, 0, 0));
                Datetime endOfDay   = Datetime.newInstance(today, Time.newInstance(23, 59, 59, 999));
                
                List<Day_Visit_Plan__c> plans = [
                    SELECT Id, Check_In_Date_Time__c, OwnerId
                    FROM Day_Visit_Plan__c
                    WHERE OwnerId = :UserInfo.getUserId()
                    AND Check_In_Date_Time__c >= :startOfDay
                    AND Check_In_Date_Time__c <= :endOfDay
                    LIMIT 1
                ];
                System.debug('plans-->'+ plans);
                
                if(plans.isEmpty()){
                    for(Account retailer : newRetailersList){
                        retailer.addError('You must perform today\'s Check-In before creating a Retailer record.');
                    }
                }
            }
        }catch(Exception ex){
            System.debug('Error : ' + ex.getMessage());
            System.debug('Line Number : ' + ex.getLineNumber());
        }
    }
    
    public void afterInsert(List<Account> newRetailersList){
        System.debug('newRetailersList-->' + newRetailersList);
        try{
            if(!newRetailersList.isEmpty() && newRetailersList != null){
                Date today = Date.today();
                Datetime startOfDay = Datetime.newInstance(today, Time.newInstance(0,0,0,0));
                Datetime endOfDay   = Datetime.newInstance(today, Time.newInstance(23,59,59,999));
                
                List<Day_Visit_Plan__c> todaysPlans = [
                    SELECT Id
                    FROM Day_Visit_Plan__c
                    WHERE OwnerId = :UserInfo.getUserId()
                    AND Check_In_Date_Time__c >= :startOfDay
                    AND Check_In_Date_Time__c <= :endOfDay
                    LIMIT 1
                ];
                System.debug('todaysPlans-->' + todaysPlans);
                
                if (todaysPlans == null || todaysPlans.isEmpty()) {
                    for (Account retailer : newRetailersList) {
                        retailer.addError('Visit cannot be created because no Day Visit Plan (Check-In) exists for today.');
                    }
                    return;
                }
                
                Id todaysPlanId = todaysPlans[0].Id;
                List<Visit__c> visitsToInsert = new List<Visit__c>();
                List<Account> retailerToUpdate = new List<Account>();
                
                for (Account retailer : newRetailersList) {
                    if (retailer.Id != null) { 
                        Visit__c v = new Visit__c();
                        v.Farmer__c = retailer.Id;
                        v.Punch_In_Date_Time__c = System.now();
                        v.Day_Visit_Plan__c = todaysPlanId;
                        visitsToInsert.add(v);
                        
                        Account fUpdate = new Account(Id = retailer.Id);
                        fUpdate.Punch_In_Done_for_the_Day__c = true;
                        retailerToUpdate.add(fUpdate);
                    }
                }
                
                if (!visitsToInsert.isEmpty()) {
                    System.debug('visitsToInsert-->' + visitsToInsert);
                    insert visitsToInsert;
                }
                if (!retailerToUpdate.isEmpty()) {
                    update retailerToUpdate;
                }
            }
        }catch(Exception ex){
            System.debug('Error : ' + ex.getMessage());
            System.debug('Line : ' + ex.getLineNumber());
        }
    }
}