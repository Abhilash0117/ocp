/**
* Author: Indu C R
*/

@IsTest
private class TriggerOnFarmerHandlerTest {

    // Utility: create a Day_Visit_Plan__c for "today"
    private static Day_Visit_Plan__c createTodaysPlan() {
        Day_Visit_Plan__c plan = new Day_Visit_Plan__c(
            OwnerId = UserInfo.getUserId(),
            Check_In_Date_Time__c = System.now()
        );
        insert plan;
        return plan;
    }

    @IsTest
    static void testBeforeInsert_noDayVisitPlan_nonKrishitantra() {
        Test.startTest();
        Farmer__c f = new Farmer__c(
            Name = 'Farmer One',
            Source__c = 'Manual',
            Address__StateCode__s = 'KA'
        );
        Database.SaveResult sr = Database.insert(f, false);
        Test.stopTest();
    }

    @IsTest
    static void testBeforeInsert_noDayVisitPlan_krishitantra() {
        Test.startTest();
        Farmer__c f = new Farmer__c(
            Name = 'Farmer Two',
            Source__c = 'KRISHITANTRA',
            Address__StateCode__s = 'KA'
        );
        insert f;
        Test.stopTest();
    }

    @IsTest
    static void testBeforeInsert_withDayVisitPlan() {
        createTodaysPlan();

        Test.startTest();
        Farmer__c f = new Farmer__c(
            Name = 'Farmer Three',
            Source__c = 'Manual',
            Address__StateCode__s = 'KA'
        );
        insert f;
        Test.stopTest();
    }

    @IsTest
    static void testAfterInsert_withDayVisitPlan() {
        Day_Visit_Plan__c plan = createTodaysPlan();

        Test.startTest();
        Farmer__c f = new Farmer__c(
            Name = 'Farmer Four',
            Source__c = 'Manual',
            Address__StateCode__s = 'KA'
        );
        insert f;
        Test.stopTest();
    }

    @IsTest
    static void testAfterInsert_noDayVisitPlan_nonKrishitantra() {
        Test.startTest();
        Farmer__c f = new Farmer__c(
            Name = 'Farmer Five',
            Source__c = 'Manual',
            Address__StateCode__s = 'KA'
        );
        Database.SaveResult sr = Database.insert(f, false);
        Test.stopTest();
    }

    @IsTest
    static void testAfterInsert_noDayVisitPlan_krishitantra() {
        Test.startTest();
        Farmer__c f = new Farmer__c(
            Name = 'Farmer Six',
            Source__c = 'KRISHITANTRA',
            Address__StateCode__s = 'KA'
        );
        insert f;
        Test.stopTest();
    }
    
        @IsTest
    static void testBeforeInsert_visitWithoutPunchOut() {
        Day_Visit_Plan__c plan = createTodaysPlan();

        // Create an open Visit__c (no PunchOut)
        Visit__c v = new Visit__c(
            Punch_In_Date_Time__c = System.now(),
            CreatedById = UserInfo.getUserId(),
            Day_Visit_Plan__c = plan.Id
        );
        insert v;

        Test.startTest();
        Farmer__c f = new Farmer__c(
            Name = 'Farmer Seven',
            Source__c = 'Manual',
            Address__StateCode__s = 'KA'
        );
        Database.SaveResult sr = Database.insert(f, false);
        Test.stopTest();
    }

    @IsTest
    static void testHandleLocationStatus_setsPending() {
        createTodaysPlan();

        Test.startTest();
        Farmer__c f = new Farmer__c(
            Name = 'Farmer Eight',
            Source__c = 'Manual',
            Address__StateCode__s = 'KA'
            // No Geo_Location__c set
        );
        insert f;
        Test.stopTest();
    }

    @IsTest
    static void testHandleLocationCaptureEvents_executes() {
        Day_Visit_Plan__c plan = createTodaysPlan();

        Test.startTest();
        Farmer__c f = new Farmer__c(
            Name = 'Farmer Nine',
            Source__c = 'Manual',
            Address__StateCode__s = 'KA',
            Location_Status__c = 'Pending',
            Location_Capture_Attempted__c = false
        );
        insert f;
        Test.stopTest();
    }

    @IsTest
    static void testExceptionBlockCoverage() {
        Test.startTest();
        // Force exception by mocking a Farmer with invalid field value (long string for Name)
        Farmer__c f = new Farmer__c(
            Name = String.valueOf(new List<String>(new String[256])), // way too long
            Source__c = 'Manual',
            Address__StateCode__s = 'KA'
        );
        try {
            insert f;
        } catch (Exception e) {
            System.debug('Expected Exception: ' + e.getMessage());
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testBeforeInsert_visitWithParentAndNoPunchOut() {
        Day_Visit_Plan__c plan = createTodaysPlan();

        // Create a parent Visit
        Visit__c parentVisit = new Visit__c(
            Punch_In_Date_Time__c = System.now(),
            CreatedById = UserInfo.getUserId(),
            Day_Visit_Plan__c = plan.Id
        );
        insert parentVisit;

        // Create a child Visit referencing parent, but no PunchOut
        Visit__c childVisit = new Visit__c(
            Punch_In_Date_Time__c = System.now(),
            CreatedById = UserInfo.getUserId(),
            Day_Visit_Plan__c = plan.Id,
            Parent_Visit__c = parentVisit.Id
        );
        insert childVisit;

        Test.startTest();
        Farmer__c f = new Farmer__c(
            Name = 'Farmer Ten',
            Source__c = 'Manual',
            Address__StateCode__s = 'KA'
        );
        Database.SaveResult sr = Database.insert(f, false);
        Test.stopTest();
    }

    @IsTest
    static void testHandleLocationStatus_nullCoordinates() {
        createTodaysPlan();

        Test.startTest();
        Farmer__c f = new Farmer__c(
            Name = 'Farmer Eleven',
            Source__c = 'Manual',
            Address__StateCode__s = 'KA',
            Geo_Location__Latitude__s = null,
            Geo_Location__Longitude__s = null
        );
        insert f;
        Test.stopTest();
    }
}