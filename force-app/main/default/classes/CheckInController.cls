public with sharing class CheckInController {
    /*@AuraEnabled(cacheable=true)
    public static Boolean hasExistingVisitToday() {
        try {
            Id userId = UserInfo.getUserId();
            System.debug('Checking existing visits for user: ' + userId);
            
            if (userId == null) {
                throw new AuraHandledException('User not found.');
            }
            
            Date today = Date.today();
            DateTime startOfDay = DateTime.newInstance(today, Time.newInstance(0, 0, 0, 0));
            DateTime endOfDay = DateTime.newInstance(today, Time.newInstance(23, 59, 59, 999));
            
            System.debug('Checking visits between: ' + startOfDay + ' and ' + endOfDay);
            
            List<Day_Visit_Plan__c> existingPlans = [
                SELECT Id, Check_In_Date_Time__c 
                FROM Day_Visit_Plan__c 
                WHERE User__c = :userId 
                AND Check_In_Date_Time__c >= :startOfDay
                AND Check_In_Date_Time__c <= :endOfDay
                LIMIT 1
            ];
            
            System.debug('Found ' + existingPlans.size() + ' existing visits today');
            if (!existingPlans.isEmpty()) {
                System.debug('Existing visit found with check-in time: ' + existingPlans[0].Check_In_Date_Time__c);
            }
            
            return !existingPlans.isEmpty();
            
        } catch (Exception e) {
            System.debug('Error in hasExistingVisitToday: ' + e.getMessage() + '\n' + e.getStackTraceString());
            throw new AuraHandledException('Error checking existing visits: ' + e.getMessage());
        }
    }*/

    public class VisitCheckResult {
    @AuraEnabled public Boolean hasExistingVisit;
    @AuraEnabled public String checkInTime;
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
            SELECT Id, Check_In_Date_Time__c 
            FROM Day_Visit_Plan__c 
            WHERE User__c = :userId 
            AND Check_In_Date_Time__c >= :startOfDay
            AND Check_In_Date_Time__c <= :endOfDay
            LIMIT 1
        ];

        if (!existingPlans.isEmpty()) {
            result.hasExistingVisit = true;
            result.checkInTime = String.valueOf(existingPlans[0].Check_In_Date_Time__c.format());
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
        try {
            Id currentUserId = UserInfo.getUserId();
            System.debug('Creating day visit for user: ' + currentUserId);
            System.debug('With coordinates - Latitude: ' + latitude + ', Longitude: ' + longitude);
            
            if (currentUserId == null) {
                throw new AuraHandledException('User not found.');
            }

            // First verify no existing visit exists (double-check)
            VisitCheckResult visitResult = hasExistingVisitToday();
System.debug('Double-check existing visit result: ' + visitResult.hasExistingVisit);

if (visitResult.hasExistingVisit) {
    throw new AuraHandledException('You have already checked in today.');
}


            DateTime checkInTime = System.now();
            System.debug('Creating visit with check-in time: ' + checkInTime);
            
            Day_Visit_Plan__c visit = new Day_Visit_Plan__c(
                Check_In_Date_Time__c = checkInTime,
                User__c = currentUserId,
                Check_In_GeoLocation__Latitude__s = latitude,
                Check_In_GeoLocation__Longitude__s = longitude
            );

            insert visit;
            System.debug('Visit created successfully with ID: ' + visit.Id);
            
            // Return the created record with some basic info
            Day_Visit_Plan__c createdVisit = [SELECT Id, Name, Check_In_Date_Time__c 
                    FROM Day_Visit_Plan__c 
                    WHERE Id = :visit.Id];
            
            System.debug('Returning visit record: ' + JSON.serializePretty(createdVisit));
            return createdVisit;
                    
        } catch (Exception e) {
            System.debug('Error in createDayVisit: ' + e.getMessage() + '\n' + e.getStackTraceString());
            throw new AuraHandledException('Check-in failed: ' + e.getMessage());
        }
    }
}