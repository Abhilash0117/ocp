public without sharing class DayVisitPlanHelper {

    private static DayVisitPlanHelper instance;

    // Singleton getter
    public static DayVisitPlanHelper getInstance() {
        if (instance == null) {
            instance = new DayVisitPlanHelper();
        }
        return instance;
    }

    // Main validation method
    public void validateUniqueDayVisitPlan(List<Day_Visit_Plan__c> newRecords, Boolean isInsert) {
        if (newRecords == null || newRecords.isEmpty()) return;

        Date today = Date.today();

        Set<String> userDateKeys = new Set<String>();
        Map<String, List<Day_Visit_Plan__c>> duplicateCheckMap = new Map<String, List<Day_Visit_Plan__c>>();
        List<Day_Visit_Plan__c> validRecords = new List<Day_Visit_Plan__c>();
        Set<Id> userIdsInTrigger = new Set<Id>();

        for (Day_Visit_Plan__c dvp : newRecords) {
            if (dvp.Check_In_Date_Time__c == null) {
                dvp.addError('Check-In Date/Time cannot be blank.');
                continue;
            }

            if (dvp.User__c == null) {
                dvp.addError('User cannot be blank.');
                continue;
            }

            Date visitDate = dvp.Check_In_Date_Time__c.date();

            if (!isInsert) {
                Day_Visit_Plan__c oldDvp = (Day_Visit_Plan__c) Trigger.oldMap.get(dvp.Id);
                if (oldDvp != null) {
                    if (oldDvp.Check_In_Date_Time__c != null && oldDvp.Check_In_Date_Time__c.date() != visitDate) {
                        dvp.addError('You cannot change the Check-In Date after creation.');
                        continue;
                    }
                    if (oldDvp.User__c != dvp.User__c) {
                        dvp.addError('You cannot change the User after creation.');
                        continue;
                    }
                }
            }

            if (visitDate != today) {
                dvp.addError('Check-In Date/Time must be today\'s date.');
                continue;
            }

            String key = dvp.User__c + '-' + visitDate.format();
            if (!duplicateCheckMap.containsKey(key)) {
                duplicateCheckMap.put(key, new List<Day_Visit_Plan__c>());
            }
            duplicateCheckMap.get(key).add(dvp);

            validRecords.add(dvp);
            userDateKeys.add(key);
            userIdsInTrigger.add(dvp.User__c);
        }

        if (validRecords.isEmpty()) return;

        List<Day_Visit_Plan__c> existingPlans = [
            SELECT Id, Check_In_Date_Time__c, User__c
            FROM Day_Visit_Plan__c
            WHERE User__c IN :userIdsInTrigger
            AND Check_In_Date_Time__c >= :today
            AND Check_In_Date_Time__c < :today.addDays(1)
        ];

        Set<String> existingKeys = new Set<String>();
        for (Day_Visit_Plan__c plan : existingPlans) {
            if (plan.User__c != null && plan.Check_In_Date_Time__c != null) {
                String key = plan.User__c + '-' + plan.Check_In_Date_Time__c.date().format();
                existingKeys.add(key);
            }
        }

        for (String key : duplicateCheckMap.keySet()) {
            List<Day_Visit_Plan__c> entries = duplicateCheckMap.get(key);

            if (isInsert && existingKeys.contains(key)) {
                for (Day_Visit_Plan__c rec : entries) {
                    rec.addError('This user already has a Day Visit Plan for today.');
                }
            }

            if (entries.size() > 1) {
                for (Day_Visit_Plan__c rec : entries) {
                    rec.addError('You are creating multiple Day Visit Plans for the same user today in this transaction.');
                }
            }
        }
    }


    /*public static void validateUniqueDayVisitPlan(List<Day_Visit_Plan__c> newRecords, Boolean isInsert) {
        if (newRecords == null || newRecords.isEmpty()) return;

        Date today = Date.today();

        // Set of keys used to identify duplicate (UserId + Date)
        Set<String> userDateKeys = new Set<String>();
        Map<String, List<Day_Visit_Plan__c>> duplicateCheckMap = new Map<String, List<Day_Visit_Plan__c>>();
        List<Day_Visit_Plan__c> validRecords = new List<Day_Visit_Plan__c>();
        Set<Id> userIdsInTrigger = new Set<Id>();

        for (Day_Visit_Plan__c dvp : newRecords) {
            if (dvp.Check_In_Date_Time__c == null) {
                dvp.addError('Check-In Date/Time cannot be blank.');
                continue;
            }

            if (dvp.User__c == null) {
                dvp.addError('User cannot be blank.');
                continue;
            }

            Date visitDate = dvp.Check_In_Date_Time__c.date();

            // Prevent changing Check-In Date or User__c on update
            if (!isInsert) {
                Day_Visit_Plan__c oldDvp = (Day_Visit_Plan__c) Trigger.oldMap.get(dvp.Id);
                if (oldDvp != null) {
                    if (oldDvp.Check_In_Date_Time__c != null && oldDvp.Check_In_Date_Time__c.date() != visitDate) {
                        dvp.addError('You cannot change the Check-In Date after creation.');
                        continue;
                    }
                    if (oldDvp.User__c != dvp.User__c) {
                        dvp.addError('You cannot change the User after creation.');
                        continue;
                    }
                }
            }

            // Enforce today's date
            if (visitDate != today) {
                dvp.addError('Check-In Date/Time must be today\'s date.');
                continue;
            }

            String key = dvp.User__c + '-' + visitDate.format();
            if (!duplicateCheckMap.containsKey(key)) {
                duplicateCheckMap.put(key, new List<Day_Visit_Plan__c>());
            }
            duplicateCheckMap.get(key).add(dvp);

            validRecords.add(dvp);
            userDateKeys.add(key);
            userIdsInTrigger.add(dvp.User__c);
        }

        if (validRecords.isEmpty()) return;

        // Query existing plans by users for today
        List<Day_Visit_Plan__c> existingPlans = [
            SELECT Id, Check_In_Date_Time__c, User__c
            FROM Day_Visit_Plan__c
            WHERE User__c IN :userIdsInTrigger
            AND Check_In_Date_Time__c >= :today
            AND Check_In_Date_Time__c < :today.addDays(1)
        ];

        Set<String> existingKeys = new Set<String>();
        for (Day_Visit_Plan__c plan : existingPlans) {
            if (plan.User__c != null && plan.Check_In_Date_Time__c != null) {
                String key = plan.User__c + '-' + plan.Check_In_Date_Time__c.date().format();
                existingKeys.add(key);
            }
        }

        // Apply errors
        for (String key : duplicateCheckMap.keySet()) {
            List<Day_Visit_Plan__c> entries = duplicateCheckMap.get(key);

            if (isInsert && existingKeys.contains(key)) {
                for (Day_Visit_Plan__c rec : entries) {
                    rec.addError('This user already has a Day Visit Plan for today.');
                }
            }

            if (entries.size() > 1) {
                for (Day_Visit_Plan__c rec : entries) {
                    rec.addError('You are creating multiple Day Visit Plans for the same user today in this transaction.');
                }
            }
        }
    }*/
}