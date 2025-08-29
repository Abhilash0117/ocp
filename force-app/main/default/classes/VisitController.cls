public class VisitController{
    
    /*@AuraEnabled
public static Visit__c createVisitForToday(String eventId, Decimal latitude, Decimal longitude) {
Visit__c visit;

try {
Id currentUserId = UserInfo.getUserId();
if (currentUserId == null) {
System.debug('Error: Current user not found');
return null;
}

Date today = Date.today();
DateTime startOfDay = DateTime.newInstance(today, Time.newInstance(0, 0, 0, 0));
DateTime endOfDay = DateTime.newInstance(today, Time.newInstance(23, 59, 59, 999));

System.debug('Day Visit Plans for User: ' + currentUserId);

List<Day_Visit_Plan__c> plans = [
SELECT Id, Check_In_Date_Time__c FROM Day_Visit_Plan__c
WHERE User__c = :currentUserId
AND Check_In_Date_Time__c >= :startOfDay AND Check_In_Date_Time__c <= :endOfDay
ORDER BY Check_In_Date_Time__c DESC LIMIT 1 
];
System.debug('Fetched Plans: ' + plans);

if (plans.isEmpty()) {
System.debug('No Day Visit Plan found for today for user: ' + currentUserId);

Integer todayPlans = [
SELECT COUNT() FROM Day_Visit_Plan__c 
WHERE User__c = :currentUserId AND DAY_ONLY(Check_In_Date_Time__c) = :today
];

if (todayPlans == 0) {
throw new AuraHandledException('No Day Visit Plan exists for today. Please check in first.');
} else {
throw new AuraHandledException('No valid Day Visit Plan found for the current time range.');
}
}

System.debug('Creating new Visit record');
visit = new Visit__c(
Day_Visit_Plan__c = plans[0].Id,
Punch_In_Date_Time__c = System.now(),
Punch_In_GeoLocation__Latitude__s = latitude,
Punch_In_GeoLocation__Longitude__s = longitude
);

insert visit;
System.debug('Visit created successfully with ID: ' + visit.Id);

if (String.isNotBlank(eventId)) {
System.debug('Updating Event with ID: ' + eventId);
Event eventToUpdate = new Event(
Id = eventId,
WhatId = visit.Id
);
update eventToUpdate;
System.debug('Event updated successfully');
}

visit = [
SELECT Id, Name, Punch_In_Date_Time__c, Punch_Out_Date_Time__c,
Punch_In_GeoLocation__Latitude__s, Punch_In_GeoLocation__Longitude__s
FROM Visit__c
WHERE Id = :visit.Id
LIMIT 1
];
return visit;

} catch (Exception e) {
// Apex to LWC communication
throw new AuraHandledException('No Day Visit Plan exists for today. Kindly Check-In first');
}
}*/
    
    /* @AuraEnabled
public static Visit__c createVisitForToday(String eventId, Decimal latitude, Decimal longitude) {
Visit__c visit;

try {
Id currentUserId = UserInfo.getUserId();
if (currentUserId == null) {
throw new AuraHandledException('User not found.');
}

Date today = Date.today();
DateTime startOfDay = DateTime.newInstance(today, Time.newInstance(0, 0, 0, 0));
DateTime endOfDay = DateTime.newInstance(today, Time.newInstance(23, 59, 59, 999));

List<Day_Visit_Plan__c> plans = [
SELECT Id, Check_In_Date_Time__c 
FROM Day_Visit_Plan__c
WHERE User__c = :currentUserId
AND Check_In_Date_Time__c >= :startOfDay AND Check_In_Date_Time__c <= :endOfDay
ORDER BY Check_In_Date_Time__c DESC
LIMIT 1
];

if (plans.isEmpty()) {
Integer todayPlans = [
SELECT COUNT() 
FROM Day_Visit_Plan__c 
WHERE User__c = :currentUserId AND DAY_ONLY(Check_In_Date_Time__c) = :today
];

if (todayPlans == 0) {
throw new AuraHandledException('No Day Visit Plan exists for today. Please check in first.');
} else {
throw new AuraHandledException('No valid Day Visit Plan found in the current time range.');
}
}

visit = new Visit__c(
Day_Visit_Plan__c = plans[0].Id,
Punch_In_Date_Time__c = System.now(),
Punch_In_GeoLocation__Latitude__s = latitude,
Punch_In_GeoLocation__Longitude__s = longitude
);

insert visit;

if (String.isNotBlank(eventId)) {
update new Event(Id = eventId, WhatId = visit.Id);
}

return [
SELECT Id, Name, Punch_In_Date_Time__c, Punch_Out_Date_Time__c,
Punch_In_GeoLocation__Latitude__s, Punch_In_GeoLocation__Longitude__s
FROM Visit__c
WHERE Id = :visit.Id
LIMIT 1
];

} catch (AuraHandledException ahe) {
// Pass it back as is
throw ahe;
} catch (Exception e) {
// Log original exception, then pass a generic error
System.debug('Unexpected error in createVisitForToday: ' + e.getMessage());
throw new AuraHandledException('Unexpected error occurred while creating the visit. Please contact admin.');
}
}*/
    @AuraEnabled
    public static Visit__c createVisitForToday(String eventId, Decimal latitude, Decimal longitude) {
        Visit__c visit;
        
        try {
            Id currentUserId = UserInfo.getUserId();
            if (currentUserId == null) {
                throw new AuraHandledException('User not found.');
            }
            
            List<Visit__c> existingOpenVisits = [ SELECT Id, Name  FROM Visit__c WHERE CreatedById = :currentUserId
                                                 AND CreatedDate = TODAY
                                                 AND Punch_Out_Date_Time__c = null 
                                                 LIMIT 1
                                                ];
            if(!existingOpenVisits.isEmpty()){
                throw new AuraHandledException('Please punch out your previous visit (' + existingOpenVisits[0].Name + ') before creating a new one.');    
            }
            
            Date today = Date.today();
            DateTime startOfDay = DateTime.newInstance(today, Time.newInstance(0, 0, 0, 0));
            DateTime endOfDay = DateTime.newInstance(today, Time.newInstance(23, 59, 59, 999));
            
            List<Day_Visit_Plan__c> plans = [
                SELECT Id, Check_In_Date_Time__c 
                FROM Day_Visit_Plan__c
                WHERE User__c = :currentUserId
                AND Check_In_Date_Time__c >= :startOfDay AND Check_In_Date_Time__c <= :endOfDay
                ORDER BY Check_In_Date_Time__c DESC
                LIMIT 1
            ];
            
            if (plans.isEmpty()) {
                Integer todayPlans = [
                    SELECT COUNT() 
                    FROM Day_Visit_Plan__c 
                    WHERE User__c = :currentUserId AND DAY_ONLY(Check_In_Date_Time__c) = :today
                ];
                
                if (todayPlans == 0) {
                    throw new AuraHandledException('No Day Visit Plan exists for today. Please check in first.');
                } else {
                    throw new AuraHandledException('No valid Day Visit Plan found for the current time range.');
                }
            }
            
            if (String.isNotBlank(eventId)) {
                Event evt = [SELECT Id, WhatId FROM Event WHERE Id = :eventId LIMIT 1];
                
                if (evt.WhatId != null && evt.WhatId.getSObjectType() == Visit__c.SObjectType) {
                    throw new AuraHandledException('A Visit is already linked to this Event.');
                }
                
            }
            
            visit = new Visit__c(
                Day_Visit_Plan__c = plans[0].Id,
                Punch_In_Date_Time__c = System.now(),
                Punch_In_GeoLocation__Latitude__s = latitude,
                Punch_In_GeoLocation__Longitude__s = longitude
            );
            
            insert visit;
            
            if (String.isNotBlank(eventId)) {
                update new Event(Id = eventId, WhatId = visit.Id);
            }
            
            return [
                SELECT Id, Name, Punch_In_Date_Time__c, Punch_Out_Date_Time__c,
                Punch_In_GeoLocation__Latitude__s, Punch_In_GeoLocation__Longitude__s
                FROM Visit__c
                WHERE Id = :visit.Id
                LIMIT 1
            ];
            
        } catch (AuraHandledException ahe) {
            throw ahe;
        } catch (Exception e) {
            System.debug('Unexpected error in createVisitForToday: ' + e.getMessage());
            throw new AuraHandledException('Unexpected error occurred while creating the visit. Please contact support.');
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static String getObjectApiName(Id recordId) {
        System.debug('recordId --> ' + recordId);
        
        Schema.SObjectType sObjType = recordId.getSObjectType();
        String objectApiName = sObjType.getDescribe().getName();
        
        System.debug('Resolved Object API Name --> ' + objectApiName);
        
        return objectApiName;
    }
    
    
    @AuraEnabled
    public static Visit__c createVisitForFarmerRetailer(Id parentId, Decimal latitude, Decimal longitude) {
        Visit__c visit;
        System.debug('parentId-->' + parentId);
        System.debug('latitude-->' + latitude);
        System.debug('longitude-->' + longitude);
        
        try {
            Id currentUserId = UserInfo.getUserId();
            if (currentUserId == null) {
                throw new AuraHandledException('User not found.');
            }
            
            Schema.SObjectType sObjType = parentId.getSObjectType();
            String objectApiName = sObjType.getDescribe().getName();
            System.debug('Resolved objectApiName --> ' + objectApiName);
            
            Date today = Date.today();
            Datetime startOfDay = Datetime.newInstance(today, Time.newInstance(0,0,0,0));
            Datetime endOfDay   = Datetime.newInstance(today, Time.newInstance(23,59,59,999));
            
            List<Day_Visit_Plan__c> plans = [
                SELECT Id, Check_In_Date_Time__c 
                FROM Day_Visit_Plan__c
                WHERE User__c = :currentUserId
                AND Check_In_Date_Time__c >= :startOfDay AND Check_In_Date_Time__c <= :endOfDay
                ORDER BY Check_In_Date_Time__c DESC
                LIMIT 1
            ];
            
            if (plans.isEmpty()) {
                Integer todayPlans = [
                    SELECT COUNT() 
                    FROM Day_Visit_Plan__c 
                    WHERE User__c = :currentUserId AND DAY_ONLY(Check_In_Date_Time__c) = :today
                ];
                if (todayPlans == 0) {
                    throw new AuraHandledException('No Day Visit Plan exists for today. Please check in first.');
                } else {
                    throw new AuraHandledException('No valid Day Visit Plan found for the current time range.');
                }
            }
            
            visit = new Visit__c(
                Day_Visit_Plan__c = plans[0].Id,
                Punch_In_Date_Time__c = System.now(),
                Punch_In_GeoLocation__Latitude__s = latitude,
                Punch_In_GeoLocation__Longitude__s = longitude
            );
            
            if (objectApiName == 'Farmer__c') {
                visit.Farmer__c = parentId;
            } else if (objectApiName == 'Account') {
                visit.Retailer__c = parentId;
            } else {
                throw new AuraHandledException('Unsupported object: ' + objectApiName);
            }
            
            insert visit;
            
            if (objectApiName == 'Farmer__c') {
                update new Farmer__c(Id = parentId, Punch_In_Done_for_the_Day__c = true);
            } else if (objectApiName == 'Account') {
                update new Account(Id = parentId, Punch_In_Done_for_the_Day__c = true);
            }
            
            return [
                SELECT Id, Name, Punch_In_Date_Time__c, Punch_Out_Date_Time__c,
                Punch_In_GeoLocation__Latitude__s, Punch_In_GeoLocation__Longitude__s
                FROM Visit__c
                WHERE Id = :visit.Id
                LIMIT 1
            ];
            
        } catch (AuraHandledException ahe) {
            throw ahe;
        } catch (Exception e) {
            System.debug('Unexpected error in createVisitForToday: ' + e.getMessage());
            throw new AuraHandledException('Unexpected error occurred while creating the visit. Please contact support.');
        }
    }
    
    @AuraEnabled
    public static void checkoutVisit(Id visitId, Decimal latitude, Decimal longitude) {
        system.debug('visitId-->'+visitId);
        if (visitId == null) {
            throw new AuraHandledException('Visit Id is required');
        }
        
        try {
            Visit__c visit = [SELECT Id, Punch_Out_Date_Time__c,Punch_Out_By__c,Punch_Out_GeoLocation__Latitude__s,Punch_Out_GeoLocation__Longitude__s FROM Visit__c WHERE Id = :visitId LIMIT 1];
            
            if (visit.Punch_Out_Date_Time__c != null) {
                throw new AuraHandledException('Already punched out for this visit.');
            }
            
            visit.Punch_Out_Date_Time__c = System.now();
            visit.Punch_Out_By__c = 'User';
            visit.Punch_Out_GeoLocation__Latitude__s = latitude;
            visit.Punch_Out_GeoLocation__Longitude__s = longitude;
            
            update visit;
            
        } catch (AuraHandledException ahe) {
            throw ahe;
        } catch (QueryException qe) {
            throw new AuraHandledException('Error retrieving visit record: ' + qe.getMessage());
        } catch (DmlException de) {
            throw new AuraHandledException('Error updating visit: ' + de.getMessage());
        } catch (Exception ex) {
            throw new AuraHandledException('Unexpected error: ' + ex.getMessage());
        }
    }
    
    @AuraEnabled
    public static void checkoutVisitForFarmerRetailer(Id recordId, Decimal latitude, Decimal longitude) {
        System.debug('recordId => ' + recordId);
        System.debug('latitude => ' + latitude);
        System.debug('longitude => ' + longitude);
        if (recordId == null) {
            throw new AuraHandledException('Record Id is required');
        }
        
        try {
            Visit__c visit = [
                SELECT Id, Punch_Out_Date_Time__c, Punch_Out_By__c,
                Punch_Out_GeoLocation__Latitude__s, Punch_Out_GeoLocation__Longitude__s,
                Farmer__c, Retailer__c
                FROM Visit__c
                WHERE (Farmer__c = :recordId OR Retailer__c = :recordId)
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];
            
            if (visit.Punch_Out_Date_Time__c != null) {
                throw new AuraHandledException('Already punched out for this visit.');
            }
            
            visit.Punch_Out_Date_Time__c = System.now();
            visit.Punch_Out_By__c = UserInfo.getName();
            visit.Punch_Out_GeoLocation__Latitude__s = latitude;
            visit.Punch_Out_GeoLocation__Longitude__s = longitude;
            
            update visit;
        } 
        catch (AuraHandledException ahe) {
            throw ahe;
        } 
        catch (QueryException qe) {
            throw new AuraHandledException('Error retrieving record: ' + qe.getMessage());
        } 
        catch (DmlException de) {
            throw new AuraHandledException('Error updating record: ' + de.getMessage());
        } 
        catch (Exception ex) {
            throw new AuraHandledException('Unexpected error: ' + ex.getMessage());
        }
    }
    
    
}