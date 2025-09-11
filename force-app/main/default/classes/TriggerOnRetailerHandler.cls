/**
 * @author   Umesh Dadhaniya
 * @date     28-Aug-2025
 * @description  Handler class for Retailer(Account) trigger logic.
 */
public class TriggerOnRetailerHandler {
    
    Private static TriggerOnRetailerHandler handlerInstance;
    public static List<Day_Visit_Plan__c> todaysPlans;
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
        System.debug('newRetailersList-->' + newRetailersList);
        try{
            if(newRetailersList == null || newRetailersList.isEmpty()) return;
            
            Id currentUserId = UserInfo.getUserId();
            
            Date today = Date.today();
            Datetime startOfDay = Datetime.newInstance(today, Time.newInstance(0, 0, 0, 0));
            Datetime endOfDay   = Datetime.newInstance(today, Time.newInstance(23, 59, 59, 999));
            
            todaysPlans = [
            SELECT Id, Check_In_Date_Time__c, OwnerId
            FROM Day_Visit_Plan__c
            WHERE OwnerId = :currentUserId
            AND Check_In_Date_Time__c >= :startOfDay
            AND Check_In_Date_Time__c <= :endOfDay
            LIMIT 1
        ];
            System.debug('todaysPlans-->' + todaysPlans);
            
            if(todaysPlans.isEmpty()){
                for(Account retailer : newRetailersList){
                    retailer.addError('Please do Check-In before creating a Retailer record.');
                }
                return;
            }
            
            List<Visit__c> lastVisit = [
            SELECT Id, Name, Punch_Out_Date_Time__c,
                   Punch_Out_GeoLocation__Latitude__s, Punch_Out_GeoLocation__Longitude__s
            FROM Visit__c
            WHERE CreatedById = :currentUserId AND Is_Parent__c = False
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
            
            
            if(!lastVisit.isEmpty()){
                if(lastVisit != null && lastVisit[0].Punch_Out_Date_Time__c == null) {
                    for(Account retailer : newRetailersList){
                        retailer.addError('Please do Punch out for the visit "' + lastVisit[0].Name + '" before creating a Retailer record.');
                        
                    }
                    return;
                }
            }
            
            
            for(Account retailer : newRetailersList){
                retailer.Punch_In_Done_for_the_Day__c = true;
            }
            handleLocationStatus(newRetailersList);
            
        }catch(Exception ex){
            System.debug('Error : ' + ex.getMessage());
            System.debug('Line Number : ' + ex.getLineNumber());
        }
    }
    
    
    public void afterInsert(List<Account> newRetailersList){
        System.debug('newRetailersList-->' + newRetailersList);
        try{
            if(!newRetailersList.isEmpty() && newRetailersList != null){
                System.debug('todaysPlans-->' + todaysPlans);
                
                if (todaysPlans == null || todaysPlans.isEmpty()) {
                    for (Account retailer : newRetailersList) {
                        retailer.addError('Please do Check-In before creating a Retailer record.');
                    }
                    return;
                }
                
                Id todaysPlanId = todaysPlans[0].Id;
                List<Visit__c> visitsToInsert = new List<Visit__c>();
                List<Account> retailerToUpdate = new List<Account>();
                
                for (Account retailer : newRetailersList) {
                    if (retailer.Id != null) {
                        Visit__c v = new Visit__c();
                        v.Retailer__c = retailer.Id;
                        v.Visit_Type__c = 'New';
                        v.Punch_In_Date_Time__c = System.now();
                        v.Day_Visit_Plan__c = todaysPlanId;
                        visitsToInsert.add(v);
                        
                    }
                }
                
                if (!visitsToInsert.isEmpty()) {
                    System.debug('visitsToInsert-->' + visitsToInsert);
                    insert visitsToInsert;
                    
                }
                
                
                handleLocationCaptureEvents(newRetailersList, visitsToInsert);
            }
        }catch(Exception ex){
            System.debug('Error : ' + ex.getMessage());
            System.debug('Line : ' + ex.getLineNumber());
        }
    }
    
    private void handleLocationStatus(List<Account> newRetailersList) {
        System.debug('Handling location status for retailers');
        for (Account retailer : newRetailersList) {
            if (retailer.Geo_Location__Latitude__s == null &&
            retailer.Geo_Location__Longitude__s == null) {
                retailer.Location_Status__c = 'Pending';
                retailer.Location_Updated_By__c = UserInfo.getUserId();
                retailer.Location_Capture_Attempted__c = false;
            }
        }
    }
    private void handleLocationCaptureEvents(List<Account> newRetailersList, List<Visit__c> createdVisits) {
        System.debug('After insert - calling publishLocationCaptureEvents for retailers');
        
        List<Account> retailersNeedingLocation = new List<Account>();
        // Map<Id, Id> retailerToVisitMap = new Map<Id, Id>();
        
        // // Create map of retailer to visit
        // for (Visit__c visit : createdVisits) {
            //     retailerToVisitMap.put(visit.Retailer__c, visit.Id);
        // }
        
        for (Account retailer : newRetailersList) {
            if (retailer.Location_Status__c == 'Pending' && !retailer.Location_Capture_Attempted__c) {
                retailersNeedingLocation.add(retailer);
            }
        }
        
        if (!retailersNeedingLocation.isEmpty()) {
        RetailerLocationService.publishLocationCaptureEvents(retailersNeedingLocation);        }
    }
}