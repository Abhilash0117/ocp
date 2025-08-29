/**
* @author   Umesh Dadhaniya
* @date     28-Aug-2025
* @description  Handler class for Farmer__c trigger logic.
*/
public class TriggerOnFarmerHandler {
    
    Private static TriggerOnFarmerHandler handlerInstance;
    public static TriggerOnFarmerHandler getInstance(){
        try{
            if(handlerInstance == null){
                handlerInstance = new TriggerOnFarmerHandler();
            }
        }catch(Exception ex){
            System.debug('Error while creating TriggerOnFarmerHandler Instance');
        }
        return handlerInstance;
    }
    public void beforInsert(List<Farmer__c> newFarmersList){
        System.debug('newFarmersList-->'+ newFarmersList);
        try{
            if(!newFarmersList.isEmpty() && newFarmersList != null){
                Set<Id> userIds = new Set<Id>();
                for(Farmer__c farmer : newFarmersList){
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
                    for(Farmer__c farmer : newFarmersList){
                        farmer.addError('You must perform today\'s Check-In before creating a Farmer record.');
                    }
                }
            }
        }catch(Exception ex){
            System.debug('Error : ' + ex.getMessage());
            System.debug('Line Number : ' + ex.getLineNumber());
        }
    }
    
    public void afterInsert(List<Farmer__c> newFarmersList){
        System.debug('newFarmersList-->' + newFarmersList);
        try{
            if(!newFarmersList.isEmpty() && newFarmersList != null){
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
                    for (Farmer__c farmer : newFarmersList) {
                        farmer.addError('Visit cannot be created because no Day Visit Plan (Check-In) exists for today.');
                    }
                    return;
                }
                
                Id todaysPlanId = todaysPlans[0].Id;
                List<Visit__c> visitsToInsert = new List<Visit__c>();
                List<Farmer__c> farmersToUpdate = new List<Farmer__c>();
                
                for (Farmer__c farmer : newFarmersList) {
                    if (farmer.Id != null) { 
                        Visit__c v = new Visit__c();
                        v.Farmer__c = farmer.Id;
                        v.Punch_In_Date_Time__c = System.now();
                        v.Day_Visit_Plan__c = todaysPlanId;
                        visitsToInsert.add(v);
                        
                        Farmer__c fUpdate = new Farmer__c(Id = farmer.Id);
                        fUpdate.Punch_In_Done_for_the_Day__c = true;
                        farmersToUpdate.add(fUpdate);
                    }
                }
                
                if (!visitsToInsert.isEmpty()) {
                    System.debug('visitsToInsert-->' + visitsToInsert);
                    insert visitsToInsert;
                }
                if (!farmersToUpdate.isEmpty()) {
            update farmersToUpdate;
        }
            }
        }catch(Exception ex){
            System.debug('Error : ' + ex.getMessage());
            System.debug('Line : ' + ex.getLineNumber());
        }
    }
}