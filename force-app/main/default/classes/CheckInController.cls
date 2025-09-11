public with sharing class CheckInController {
    public class VisitCheckResult {
        @AuraEnabled public Boolean hasExistingVisit;
        @AuraEnabled public String checkInTime;
        @AuraEnabled public String checkOutTime;
        @AuraEnabled public Id visitId;
        @AuraEnabled public Decimal totalDistanceCovered;
    }
    
    @AuraEnabled(cacheable=true)
    public static VisitCheckResult hasExistingVisitToday() {
        VisitCheckResult result = new VisitCheckResult();
        try {
            Id userId = UserInfo.getUserId();
            Date today = Date.today();
            DateTime startOfDay = DateTime.newInstance(today, Time.newInstance(0, 0, 0, 0));
            DateTime endOfDay = DateTime.newInstance(today, Time.newInstance(23, 59, 59, 999));
            
            List<Day_Visit_Plan__c> existingPlans = [
                SELECT Id, Check_In_Date_Time__c, Check_Out_Date_Time__c,Check_Out_By__c, Total_Distance_Covered__c
                FROM Day_Visit_Plan__c 
                WHERE User__c = :userId 
                AND Check_In_Date_Time__c >= :startOfDay
                AND Check_In_Date_Time__c <= :endOfDay
                LIMIT 1
            ];
            
            if (!existingPlans.isEmpty()) {
                result.hasExistingVisit = true;
                result.visitId = existingPlans[0].Id;
                result.checkInTime = String.valueOf(existingPlans[0].Check_In_Date_Time__c.format());
                result.totalDistanceCovered = existingPlans[0].Total_Distance_Covered__c;
                if (existingPlans[0].Check_Out_Date_Time__c != null) {
                    result.checkOutTime = String.valueOf(existingPlans[0].Check_Out_Date_Time__c.format());
                }
            } else {
                result.hasExistingVisit = false;
            }
            return result;
        } catch (Exception e) {
            throw new AuraHandledException('Error checking existing visits: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Day_Visit_Plan__c createDayVisit(Decimal latitude, Decimal longitude) {
        Id currentUserId = UserInfo.getUserId();
        if (currentUserId == null) {
            throw new AuraHandledException('User not found.');
        }
        
        VisitCheckResult visitResult = hasExistingVisitToday();
        if (visitResult.hasExistingVisit) {
            throw new AuraHandledException('You have already checked in today.');
        }
        
        Day_Visit_Plan__c visit = new Day_Visit_Plan__c(
            Check_In_Date_Time__c = System.now(),
        User__c = currentUserId,
        Check_In_GeoLocation__Latitude__s = latitude,
        Check_In_GeoLocation__Longitude__s = longitude
            );
        insert visit;
        
        return [SELECT Id, Name, Check_In_Date_Time__c,Check_Out_By__c FROM Day_Visit_Plan__c WHERE Id = :visit.Id];
    }
    
    @AuraEnabled
    public static Day_Visit_Plan__c checkOutDayVisit(Decimal latitude, Decimal longitude) {
        Id currentUserId = UserInfo.getUserId();
        if (currentUserId == null) {
            throw new AuraHandledException('User not found.');
        }
        
        List<Day_Visit_Plan__c> visits = [
            SELECT Id, Check_Out_Date_Time__c ,Check_Out_By__c
            FROM Day_Visit_Plan__c
            WHERE User__c = :currentUserId
            AND Check_Out_Date_Time__c = null
            ORDER BY Check_In_Date_Time__c DESC
            LIMIT 1
        ];
        
        if (visits.isEmpty()) {
            throw new AuraHandledException('No active check-in found for today.');
        }
        
        Day_Visit_Plan__c visit = visits[0];
        visit.Check_Out_Date_Time__c = System.now();
        visit.Check_Out_By__c = 'User';
        visit.Check_Out_GeoLocation__Latitude__s = latitude;
        visit.Check_Out_GeoLocation__Longitude__s = longitude;
        update visit;
        
        return [SELECT Id, Name, Check_Out_Date_Time__c,Check_Out_By__c FROM Day_Visit_Plan__c WHERE Id = :visit.Id];
    }
}