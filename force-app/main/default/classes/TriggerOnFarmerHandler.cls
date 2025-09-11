/**
 * @author   Umesh Dadhaniya
 * @date     28-Aug-2025
 * @description  Handler class for Farmer__c trigger logic.
 */
public class TriggerOnFarmerHandler {
    
    Private static TriggerOnFarmerHandler handlerInstance;
    public static List<Day_Visit_Plan__c> todaysPlans;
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
        System.debug('newFarmersList-->' + newFarmersList);
        try{
            if(newFarmersList == null || newFarmersList.isEmpty()) return;
            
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
                for(Farmer__c farmer : newFarmersList){
                    if (farmer.Source__c != 'KRISHITANTRA') {
                        farmer.addError('Please do Check-In before creating a Farmer record.');
                    }
                }
                return;
            }
            
            List<Visit__c>  lastVisit = [
                SELECT Id, Name, Punch_Out_Date_Time__c,
                Punch_Out_GeoLocation__Latitude__s, Punch_Out_GeoLocation__Longitude__s
                FROM Visit__c
                WHERE CreatedById = :currentUserId AND Is_Parent__c = False
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];
            
            if(!lastVisit.isEmpty()){
                if(lastVisit[0]!= null && lastVisit[0].Punch_Out_Date_Time__c == null) {
                    
                    for(Farmer__c farmer : newFarmersList){
                        if(farmer.Source__c != 'KRISHITANTRA'){            
                            farmer.addError('Please do Punch out for the visit "' + lastVisit[0].Name + '" before creating a Farmer record.');     
                        }
                    }
                    return;
                }
            }
            
            
            
            for(Farmer__c farmer : newFarmersList){
                farmer.Punch_In_Done_for_the_Day__c = true;
            }
            handleLocationStatus(newFarmersList);
            
        }catch(Exception ex){
            System.debug('Error : ' + ex.getMessage());
            System.debug('Line Number : ' + ex.getLineNumber());
        }
    }
    
    public void afterInsert(List<Farmer__c> newFarmersList){
        System.debug('newFarmersList-->' + newFarmersList);
        try{
            if(!newFarmersList.isEmpty() && newFarmersList != null){
                
                System.debug('todaysPlans-->' + todaysPlans);
                
                if (todaysPlans == null || todaysPlans.isEmpty()) {
                    for (Farmer__c farmer : newFarmersList) {
                        if (farmer.Source__c != 'KRISHITANTRA') {
                            farmer.addError('Please do Check-In before creating a Farmer record.');
                        }
                    }
                    return;
                }
                
                Id todaysPlanId = todaysPlans[0].Id;
                List<Visit__c>visitsToInsert  = new List<Visit__c>();
                List<Farmer__c> farmersToUpdate = new List<Farmer__c>();
                
                for (Farmer__c farmer : newFarmersList) {
                    if (farmer.Id != null) {
                        Visit__c v = new Visit__c();
                        v.Farmer__c = farmer.Id;
                        v.Punch_In_Date_Time__c = System.now();
                        v.Day_Visit_Plan__c = todaysPlanId;
                        v.Visit_Type__c ='New';
                        visitsToInsert.add(v);
                        
                        
                    }
                }
                
                if (!visitsToInsert.isEmpty()) {
                    System.debug('visitsToInsert-->' + visitsToInsert);
                    insert visitsToInsert;
                     //FarmerLocationService.publishVisitLocationCaptureEvents(visitsToInsert);
                    
                }
                
                handleLocationCaptureEvents(newFarmersList, visitsToInsert);
            }
        }catch(Exception ex){
            System.debug('Error : ' + ex.getMessage());
            System.debug('Line : ' + ex.getLineNumber());
        }
    }
    
    
    private void handleLocationStatus(List<Farmer__c> newFarmersList) {
        System.debug('Handling location status for farmers');
        for (Farmer__c farmer : newFarmersList) {
            if (farmer.Geo_Location__Latitude__s == null &&
            farmer.Geo_Location__Longitude__s == null) {
                farmer.Location_Status__c = 'Pending';
                farmer.Location_Updated_By__c = UserInfo.getUserId();
                farmer.Location_Capture_Attempted__c = false;
            }
        }
    }
    
    
    private void handleLocationCaptureEvents(List<Farmer__c> newFarmersList, List<Visit__c> createdVisits) {
        System.debug('After insert - calling publishLocationCaptureEvents');
        
        List<Farmer__c> farmersNeedingLocation = new List<Farmer__c>();
        // Map<Id, Id> farmerToVisitMap = new Map<Id, Id>();
        
        // for (Visit__c visit : createdVisits) {
            //     farmerToVisitMap.put(visit.Farmer__c, visit.Id);
        // }
        
        for (Farmer__c farmer : newFarmersList) {
            if (farmer.Location_Status__c == 'Pending' && !farmer.Location_Capture_Attempted__c) {
                farmersNeedingLocation.add(farmer);
            }
        }
        
        if (!farmersNeedingLocation.isEmpty()) {
        FarmerLocationService.publishLocationCaptureEvents(farmersNeedingLocation);        }
    }
    
}