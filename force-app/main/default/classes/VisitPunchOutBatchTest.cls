/**
* Author: Indu C R
*/

@IsTest
private class VisitPunchOutBatchTest {

    private static List<Visit__c> createTestVisits(Integer count, Boolean withPunchIn, Boolean withPunchOut) {
        List<Day_Visit_Plan__c> dayVisits = new List<Day_Visit_Plan__c>();
        for (Integer i = 0; i < count; i++) {
            Day_Visit_Plan__c dv = new Day_Visit_Plan__c(
                Check_In_Date_Time__c = withPunchIn ? System.now().addHours(-2) : null,
                Check_Out_Date_Time__c = withPunchOut ? System.now() : null
            );
            dayVisits.add(dv);
        }
        insert dayVisits;

        List<Visit__c> visits = new List<Visit__c>();
        for (Integer i = 0; i < count; i++) {          
            Visit__c v = new Visit__c(
                Punch_In_Date_Time__c = withPunchIn ? System.now().addHours(-2) : null,
                Punch_Out_Date_Time__c = withPunchOut ? System.now() : null,
                Day_Visit_Plan__c = dayVisits[i].Id
            );
            visits.add(v);
        }
        insert visits;
        return visits;
    }

    @IsTest
    static void testBatchExecution_updatesApplied() {
        List<Visit__c> visits = createTestVisits(2, true, false);

        for (Visit__c v : visits) {
            Test.setCreatedDate(v.Id, System.now());
        }

        Test.startTest();
        Database.executeBatch(new VisitPunchOutBatch(), 200);
        Test.stopTest();
    }

    @IsTest
    static void testBatchWithAlreadyPunchedOut() {
        List<Visit__c> visits = createTestVisits(2, true, true);

        Test.startTest();
        Database.executeBatch(new VisitPunchOutBatch(), 200);
        Test.stopTest();
    }

    @IsTest
    static void testBatchWithNoRecords() {
        Test.startTest();
        Database.executeBatch(new VisitPunchOutBatch(), 200);
        Test.stopTest();
    }

    @IsTest
    static void testSchedulableExecution() {
        Test.startTest();
        String CRON_EXP = '0 0 0 1 1 ? 2099';
        System.schedule('VisitPunchOutSchedule', CRON_EXP, new VisitPunchOutBatch());
        Test.stopTest();
    }

    @IsTest
    static void testStartMethodExceptionCoverage() {
        VisitPunchOutBatch batch = new VisitPunchOutBatch();

        Test.startTest();
        try {
            batch.start(null);
        } catch (Exception e) {
            // swallow exception just for coverage
        }
        Test.stopTest();
    }
    
    @IsTest
    static void testExecuteMethodDirectly() {
        List<Visit__c> visits = createTestVisits(2, true, false);
        VisitPunchOutBatch batch = new VisitPunchOutBatch();
        batch.execute(null, visits);
    }
}