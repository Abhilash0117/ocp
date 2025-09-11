public with sharing class DayVisitController {
    
    public class VisitStatus {
        @AuraEnabled public Boolean hasStarted;
        @AuraEnabled public Boolean hasEnded;
    }
    
    @AuraEnabled(cacheable=false)
    public static VisitStatus getTodayVisitStatus() {
        VisitStatus status = new VisitStatus();
        status.hasStarted = false;
        status.hasEnded = false;
        
        try {
            Id currentUserId = UserInfo.getUserId();
            if (currentUserId == null) return status;
            
            Date today = Date.today();
            DateTime startOfDay = DateTime.newInstance(today, Time.newInstance(0, 0, 0, 0));
            DateTime endOfDay = DateTime.newInstance(today, Time.newInstance(23, 59, 59, 999));
            
            List<Day_Visit_Plan__c> visits = [
                SELECT Id, Check_In_Date_Time__c, Check_Out_Date_Time__c
                FROM Day_Visit_Plan__c
                WHERE User__c = :currentUserId
                AND (Check_In_Date_Time__c >= :startOfDay OR Check_Out_Date_Time__c >= :startOfDay)
                AND (Check_In_Date_Time__c <= :endOfDay OR Check_Out_Date_Time__c <= :endOfDay)
                LIMIT 1
            ];
            
            if (!visits.isEmpty()) {
                Day_Visit_Plan__c visit = visits[0];
                status.hasStarted = visit.Check_In_Date_Time__c != null;
                status.hasEnded = visit.Check_Out_Date_Time__c != null;
            }
            
        } catch (Exception ex) {
            System.debug('Error in getTodayVisitStatus: ' + ex.getMessage());
        }
        
        return status;
    }
    
    @AuraEnabled
    public static Id createDayVisitPlan() {
        try {
            Id currentUserId = UserInfo.getUserId();
            
            if (currentUserId == null) {
                throw new AuraHandledException('User not found.');
            }
            
            Day_Visit_Plan__c visit = new Day_Visit_Plan__c(
                Check_In_Date_Time__c = System.now(),
                User__c = currentUserId
            );
            
            insert visit;
            return visit.Id;
            
        } catch (Exception ex) {
            System.debug('Error creating Day Visit: ' + ex.getMessage());
            throw new AuraHandledException('Failed to start the day: ' + ex.getMessage());
        }
    }
    
    @AuraEnabled
    public static Boolean endDayVisit() {
        try {
            Id currentUserId = UserInfo.getUserId();
            if (currentUserId == null) throw new AuraHandledException('User not found.');
            
            Date today = Date.today();
            DateTime startOfDay = DateTime.newInstance(today, Time.newInstance(0, 0, 0, 0));
            DateTime endOfDay = DateTime.newInstance(today, Time.newInstance(23, 59, 59, 999));
            
            List<Day_Visit_Plan__c> visits = [
                SELECT Id FROM Day_Visit_Plan__c
                WHERE User__c = :currentUserId
                AND Check_In_Date_Time__c >= :startOfDay
                AND Check_In_Date_Time__c <= :endOfDay
                LIMIT 1
            ];
            
            if (visits.isEmpty()) {
                throw new AuraHandledException('No Day Visit found for today.');
            }
            
            Day_Visit_Plan__c visit = visits[0];
            visit.Check_Out_Date_Time__c = System.now();
            visit.Check_Out_By__c = 'User';
            update visit;
            
            return true;
            
        } catch (Exception ex) {
            System.debug('Error in endDayVisit: ' + ex.getMessage());
            throw new AuraHandledException('Failed to end the day: ' + ex.getMessage());
        }
    }
    
    @AuraEnabled
    public static List<Visit__c> getTodayVisits() {
        try {
            Id currentUserId = UserInfo.getUserId();
            if (currentUserId == null) return new List<Visit__c>();
            
            Date today = Date.today();
            DateTime startOfDay = DateTime.newInstance(today, Time.newInstance(0, 0, 0, 0));
            DateTime endOfDay = DateTime.newInstance(today, Time.newInstance(23, 59, 59, 999));
            
            List<Day_Visit_Plan__c> plans = [
                SELECT Id
                FROM Day_Visit_Plan__c
                WHERE User__c = :currentUserId
                AND Check_In_Date_Time__c >= :startOfDay
                AND Check_In_Date_Time__c <= :endOfDay
                LIMIT 1
            ];
            
            if (plans.isEmpty()) return new List<Visit__c>();
            
            List<Visit__c> visits = [
                SELECT Id, Name, Punch_In_Date_Time__c
                FROM Visit__c
                WHERE Day_Visit_Plan__c = :plans[0].Id
                ORDER BY CreatedDate ASC
            ];
            
            return visits;
            
        } catch (Exception e) {
            System.debug('Error in getTodayVisits: ' + e.getMessage());
            return new List<Visit__c>();
        }
    }
    
    @AuraEnabled
    public static Visit__c createVisitForToday() {
        try {
            Id currentUserId = UserInfo.getUserId();
            if (currentUserId == null) throw new AuraHandledException('User not found.');
            
            Date today = Date.today();
            DateTime startOfDay = DateTime.newInstance(today, Time.newInstance(0, 0, 0, 0));
            DateTime endOfDay = DateTime.newInstance(today, Time.newInstance(23, 59, 59, 999));
            
            List<Day_Visit_Plan__c> plans = [
                SELECT Id FROM Day_Visit_Plan__c
                WHERE User__c = :currentUserId
                AND Check_In_Date_Time__c >= :startOfDay
                AND Check_In_Date_Time__c <= :endOfDay
                LIMIT 1
            ];
            
            if (plans.isEmpty()) {
                throw new AuraHandledException('No Day Visit record found for today.');
            }
            
            Visit__c visit = new Visit__c(
                Day_Visit_Plan__c = plans[0].Id,
                Punch_In_Date_Time__c = System.now()
            );
            insert visit;
            
            return [
                SELECT Id, Name, Punch_In_Date_Time__c, Punch_Out_Date_Time__c
                FROM Visit__c
                WHERE Id = :visit.Id
            ];
            
        } catch (Exception e) {
            System.debug('Error creating visit: ' + e.getMessage());
            throw new AuraHandledException('Visit creation failed: ' + e.getMessage());
        }
    }

 @AuraEnabled(cacheable=true)
public static Boolean hasDayVisitPlanForToday() {
    Id currentUserId = UserInfo.getUserId();
    Date today = Date.today();

    
    Datetime startOfDay = Datetime.newInstance(today, Time.newInstance(0,0,0,0));
    Datetime endOfDay   = Datetime.newInstance(today, Time.newInstance(23,59,59,999));

    Integer countPlans = [SELECT COUNT() 
                          FROM Day_Visit_Plan__c
                          WHERE User__c = :currentUserId
                          AND CreatedDate >= :startOfDay
                          AND CreatedDate <= :endOfDay];

    return countPlans > 0;
}


    
    /*@AuraEnabled
public static Map<String, Object> getDayVisitAndVisitsByDate(String selectedDate) {
System.debug('selectedDate (string) --> ' + selectedDate);
Map<String, Object> result = new Map<String, Object>();
result.put('hasDayVisit', false);
result.put('visits', new List<Visit__c>());

try {
Id userId = UserInfo.getUserId();
if (userId == null || String.isBlank(selectedDate)) return result;

Date parsedDate = Date.valueOf(selectedDate);
DateTime startOfDay = DateTime.newInstance(parsedDate, Time.newInstance(0, 0, 0, 0));
DateTime endOfDay = DateTime.newInstance(parsedDate, Time.newInstance(23, 59, 59, 999));

List<Day_Visit_Plan__c> dayPlans = [
SELECT Id, Check_In_Date_Time__c
FROM Day_Visit_Plan__c
WHERE User__c = :userId
AND Check_In_Date_Time__c >= :startOfDay
AND Check_In_Date_Time__c <= :endOfDay
LIMIT 1
];

System.debug('dayPlans --> ' + dayPlans);

if (!dayPlans.isEmpty()) {
Id dayPlanId = dayPlans[0].Id;
List<Visit__c> visits = [
SELECT Id, Name, Punch_In_Date_Time__c, Punch_Out_Date_Time__c
FROM Visit__c
WHERE Day_Visit_Plan__c = :dayPlanId
ORDER BY Punch_In_Date_Time__c ASC
];
result.put('hasDayVisit', true);
result.put('visits', visits);
}

} catch (Exception ex) {
System.debug('Error in getDayVisitAndVisitsByDate: ' + ex.getMessage());
}

System.debug('result --> ' + result);
return result;
}*/
    
    @AuraEnabled
    public static Map<String, Object> getDayVisitAndVisitsByDate(String selectedDate) {
        Map<String, Object> result = new Map<String, Object>();
        result.put('hasDayVisit', false);
        result.put('hasStarted', false);
        result.put('hasEnded', false);
        result.put('visits', new List<Visit__c>());
        
        try {
            Id userId = UserInfo.getUserId();
            if (userId == null || String.isBlank(selectedDate)) return result;
            
            Date parsedDate = Date.valueOf(selectedDate);
            DateTime startOfDay = DateTime.newInstance(parsedDate, Time.newInstance(0, 0, 0, 0));
            DateTime endOfDay = DateTime.newInstance(parsedDate, Time.newInstance(23, 59, 59, 999));
            
            List<Day_Visit_Plan__c> dayPlans = [
                SELECT Id, Check_In_Date_Time__c, Check_Out_Date_Time__c
                FROM Day_Visit_Plan__c
                WHERE User__c = :userId
                AND Check_In_Date_Time__c >= :startOfDay
                AND Check_In_Date_Time__c <= :endOfDay
                LIMIT 1
            ];
            System.debug('dayPlans --> ' + dayPlans);
            
            if (!dayPlans.isEmpty()) {
                Day_Visit_Plan__c plan = dayPlans[0];
                result.put('hasDayVisit', true);
                result.put('hasStarted', plan.Check_In_Date_Time__c != null);
                result.put('hasEnded', plan.Check_Out_Date_Time__c != null);
                
                List<Visit__c> visits = [
                    SELECT Id, Name, Punch_In_Date_Time__c, Punch_Out_Date_Time__c
                    FROM Visit__c
                    WHERE Day_Visit_Plan__c = :plan.Id
                    ORDER BY Punch_In_Date_Time__c ASC
                ];
                result.put('visits', visits);
            }
            
        } catch (Exception ex) {
            System.debug('Error in getDayVisitAndVisitsByDate: ' + ex.getMessage());
        }
        
        return result;
    }
    
    @AuraEnabled
    public static void checkoutVisit(Id visitId) {
        if (visitId == null) {
            throw new AuraHandledException('Visit Id is required');
        }
        
        try {
            Visit__c visit = [SELECT Id FROM Visit__c WHERE Id = :visitId LIMIT 1];
            
            if (visit == null) {
                throw new AuraHandledException('Visit record not found.');
            }
            
            visit.Punch_Out_Date_Time__c = System.now();
            visit.Punch_Out_By__c = 'User';
            
            update visit;
        } catch (QueryException qe) {
            throw new AuraHandledException('Error retrieving visit record: ' + qe.getMessage());
        } catch (DmlException de) {
            throw new AuraHandledException('Error updating visit: ' + de.getMessage());
        } catch (Exception ex) {
            throw new AuraHandledException('Unexpected error: ' + ex.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Farmer__c> getFarmersByVisitId(Id visitId) {
        return [
            SELECT Id, Name, Mobile_Number__c, Email__c
            FROM Farmer__c
            WHERE Visit__c = :visitId
            ORDER BY CreatedDate ASC
        ];
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Account> getAccountsByVisitId(Id visitId) {
        return [
            SELECT Id, Name, Phone, Farmer_s_Average_Landholding_area__c, Market__c, No_Of_Retailers_Connect__c
            FROM Account
            WHERE Visit__c = :visitId
            ORDER BY CreatedDate ASC
        ];
    }
    
}