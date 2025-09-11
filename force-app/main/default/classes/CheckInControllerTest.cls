@isTest
public class CheckInControllerTest {
    @testSetup
    static void setupData() {
        // Create a test user
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User' LIMIT 1];
        User u = new User(
            Alias = 'testu',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            TimeZoneSidKey = 'America/Los_Angeles',
            ProfileId = p.Id,
            Username = 'testuser' + System.currentTimeMillis() + '@example.com'
        );
        insert u;
    }
    
    @isTest
    static void testHasExistingVisitToday_NoVisit() {
        User u = [SELECT Id FROM User WHERE Alias = 'testu' LIMIT 1];
        System.runAs(u) {
            // No visit exists yet
            CheckInController.VisitCheckResult result = CheckInController.hasExistingVisitToday();
            System.assertEquals(false, result.hasExistingVisit, 'Should not have a visit');
        }
    }
    
    @isTest
    static void testHasExistingVisitToday_WithVisit() {
        User u = [SELECT Id FROM User WHERE Alias = 'testu' LIMIT 1];
        System.runAs(u) {
            // Create a visit for today
            Day_Visit_Plan__c visit = new Day_Visit_Plan__c(
                Check_In_Date_Time__c = System.now(),
                User__c = u.Id
            );
            insert visit;
            
            // Call method
            CheckInController.VisitCheckResult result = CheckInController.hasExistingVisitToday();
            System.assertEquals(true, result.hasExistingVisit, 'Should detect existing visit');
            System.assertEquals(visit.Id, result.visitId, 'Visit ID should match');
        }
    }
    
    @isTest
    static void testCreateDayVisit_Success() {
        User u = [SELECT Id FROM User WHERE Alias = 'testu' LIMIT 1];
        System.runAs(u) {
            // Call create method when no visit exists
            Day_Visit_Plan__c createdVisit = CheckInController.createDayVisit(12.9716, 77.5946);
            System.assertNotEquals(null, createdVisit.Id, 'Visit should be created');
        }
    }
    
    @isTest
    static void testCreateDayVisit_AlreadyCheckedIn() {
        User u = [SELECT Id FROM User WHERE Alias = 'testu' LIMIT 1];
        System.runAs(u) {
            // Create existing visit
            Day_Visit_Plan__c visit = new Day_Visit_Plan__c(
                Check_In_Date_Time__c = System.now(),
                User__c = u.Id
            );
            insert visit;
            
            Boolean exceptionThrown = false;
            try {
                CheckInController.createDayVisit(12.9716, 77.5946);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            System.assertEquals(true, exceptionThrown, 'Exception should be thrown if already checked in');
        }
    }

    @isTest
    static void testCheckOutDayVisit_Success() {
        User u = [SELECT Id FROM User WHERE Alias = 'testu' LIMIT 1];
        System.runAs(u) {
            // First create a visit (check-in)
            Day_Visit_Plan__c visit = CheckInController.createDayVisit(12.9716, 77.5946);

            // Now check out
            Day_Visit_Plan__c checkedOutVisit = CheckInController.checkOutDayVisit(12.9716, 77.5946);

            System.assertNotEquals(null, checkedOutVisit.Check_Out_Date_Time__c, 'Check-out time should be set');
            System.assertEquals('User', checkedOutVisit.Check_Out_By__c, 'Check-out should be by User');
        }
    }

    @isTest
    static void testCheckOutDayVisit_NoActiveVisit() {
        User u = [SELECT Id FROM User WHERE Alias = 'testu' LIMIT 1];
        System.runAs(u) {
            Boolean exceptionThrown = false;
            try {
                // No active check-in should trigger exception
                CheckInController.checkOutDayVisit(12.9716, 77.5946);
            } catch (AuraHandledException e) {
                exceptionThrown = true;
            }
            System.assertEquals(true, exceptionThrown, 'Should throw exception if no active check-in exists');
        }
    }
}