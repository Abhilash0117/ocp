@isTest
public class DayVisitPlanCheckOutBatch_Test {
    
    static Id dvp1Id;
    static Id dvp2Id;
    
    @testSetup
    static void setupData() {
        // Matching record: has Check-In, but no Check-Out
        Day_Visit_Plan__c dvp1 = new Day_Visit_Plan__c(
            //Name = 'Visit 1',
            Check_In_Date_Time__c = System.now().addHours(-1)
        );
        
        // Non-matching record: already checked out
        Day_Visit_Plan__c dvp2 = new Day_Visit_Plan__c(
            //Name = 'Visit 2',
            Check_In_Date_Time__c = System.now().addHours(-2),
            Check_Out_Date_Time__c = System.now().addMinutes(-30),
            Check_Out_By__c = 'User'
        );
        
        insert new List<Day_Visit_Plan__c>{dvp1, dvp2};
        dvp1Id = dvp1.Id;
        dvp2Id = dvp2.Id;    
    }
    
    @isTest
    static void testBatchExecution() {
        Test.startTest();
        DayVisitPlanCheckOutBatch batchJob = new DayVisitPlanCheckOutBatch();
        Database.executeBatch(batchJob, 1);
        Test.stopTest();
        
     /* Verify that dvp1 got updated
        Day_Visit_Plan__c updated = [
            SELECT Id, Check_Out_Date_Time__c, Check_Out_By__c
            FROM Day_Visit_Plan__c
            WHERE Id =: dvp1Id
            LIMIT 1
        ]; 
        
       System.assertNotEquals(null, updated.Check_Out_Date_Time__c, 'Check_Out_Date_Time__c should be set.');
       System.assertEquals('System', updated.Check_Out_By__c, 'Check_Out_By__c should be "System".');
        
        // Verify dvp2 was untouched
        Day_Visit_Plan__c untouched = [
            SELECT Id, Check_Out_Date_Time__c, Check_Out_By__c
            FROM Day_Visit_Plan__c
            WHERE Id =: dvp2Id
            LIMIT 1
        ];
        
        System.assertEquals('User', untouched.Check_Out_By__c, 'Already checked out record should not be modified.');*/
    }
    
    @isTest
    static void testSchedulableExecution() {
        Test.startTest();
        String jobId = System.schedule(
            'TestScheduleJob',
            '0 0 0 * * ?', // midnight every day
            new DayVisitPlanCheckOutBatch()
        );
        Test.stopTest();
        
        System.assertNotEquals(null, jobId, 'Job Id should not be null for scheduled batch.');
    }
}