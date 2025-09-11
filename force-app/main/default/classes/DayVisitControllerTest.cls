/**
* Author: Indu C R
*/

@IsTest
private class DayVisitControllerTest {

    private static Day_Visit_Plan__c createDayVisitPlanForToday(Id userId) {
        Day_Visit_Plan__c plan = new Day_Visit_Plan__c(
            User__c = userId,
            Check_In_Date_Time__c = System.now().addHours(-1)
        );
        insert plan;
        return plan;
    }

    private static Visit__c createVisit(Id planId) {
        Visit__c v = new Visit__c(
            Day_Visit_Plan__c = planId,
            Punch_In_Date_Time__c = System.now()
        );
        insert v;
        return v;
    }

    @IsTest
    static void testGetTodayVisitStatus_NoRecords() {
        Test.startTest();
        DayVisitController.VisitStatus status = DayVisitController.getTodayVisitStatus();
        System.assertEquals(false, status.hasStarted);
        System.assertEquals(false, status.hasEnded);
        Test.stopTest();
    }

    @IsTest
    static void testCreateDayVisitPlan_AndEndDayVisit() {
        Test.startTest();
        Id planId = DayVisitController.createDayVisitPlan();
        System.assertNotEquals(null, planId);

        Boolean ended = DayVisitController.endDayVisit();
        System.assertEquals(true, ended);
        Test.stopTest();
    }

    @IsTest
    static void testGetTodayVisits() {
        Id userId = UserInfo.getUserId();
        Day_Visit_Plan__c plan = createDayVisitPlanForToday(userId);
        createVisit(plan.Id);

        Test.startTest();
        List<Visit__c> visits = DayVisitController.getTodayVisits();
        System.assert(visits.size() > 0);
        Test.stopTest();
    }

    @IsTest
    static void testCreateVisitForToday() {
        Id userId = UserInfo.getUserId();
        Day_Visit_Plan__c plan = createDayVisitPlanForToday(userId);

        Test.startTest();
        Visit__c v = DayVisitController.createVisitForToday();
        Test.stopTest();
    }

    @IsTest
    static void testGetDayVisitAndVisitsByDate() {
        Id userId = UserInfo.getUserId();
        Day_Visit_Plan__c plan = createDayVisitPlanForToday(userId);
        createVisit(plan.Id);

        Test.startTest();
        String today = String.valueOf(Date.today());
        Map<String, Object> result = DayVisitController.getDayVisitAndVisitsByDate(today);
        Test.stopTest();
    }

    @IsTest
    static void testCheckoutVisit() {
        Id userId = UserInfo.getUserId();
        Day_Visit_Plan__c plan = createDayVisitPlanForToday(userId);
        Visit__c v = createVisit(plan.Id);

        Test.startTest();
        DayVisitController.checkoutVisit(v.Id);
        Visit__c updated = [SELECT Punch_Out_Date_Time__c FROM Visit__c WHERE Id = :v.Id];
        Test.stopTest();
    }

    @IsTest
    static void testGetFarmersAndAccountsByVisitId() {
        Id userId = UserInfo.getUserId();
        Day_Visit_Plan__c plan = createDayVisitPlanForToday(userId);
        Visit__c v = createVisit(plan.Id);

        Farmer__c farmer = new Farmer__c(
            Name = 'Test Farmer',
            Mobile_Number__c = '9999999999',
            Email__c = 'test@example.com',
            Visit__c = v.Id,
            Address__StateCode__s = 'KA'
        );
        insert farmer;

        Account acc = new Account(
            Name = 'Test Account',
            Phone = '1234567890',
            Visit__c = v.Id,
            BillingState = 'Karnataka',
            BillingCountry = 'India'
        );
        insert acc;

        Test.startTest();
        List<Farmer__c> farmers = DayVisitController.getFarmersByVisitId(v.Id);

        List<Account> accounts = DayVisitController.getAccountsByVisitId(v.Id);
        Test.stopTest();
    }

    @IsTest
    static void testCheckoutVisit_ExceptionCase() {
        Test.startTest();
        try {
            DayVisitController.checkoutVisit(null);
        } catch (AuraHandledException e) {
        }
        Test.stopTest();
    }
}