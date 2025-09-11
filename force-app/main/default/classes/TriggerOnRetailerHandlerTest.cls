/**
* Author: Indu C R
*/

@isTest
private class TriggerOnRetailerHandlerTest {

    @testSetup
    static void makeData() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        User testUser = new User(
            Alias = 'testuser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'testuser' + System.currentTimeMillis() + '@example.com'
        );
        insert testUser;
    }

    @isTest
    static void testBeforeInsert_NoCheckIn() {
        User testUser = [SELECT Id FROM User WHERE Alias = 'testuser'];

        System.runAs(testUser) {
            Test.startTest();

            Account acc = new Account(Name = 'Retailer No Plan', Type = 'Retailer');
            List<Account> newRetailers = new List<Account>{ acc };

            // explicitly call handler
            TriggerOnRetailerHandler.getInstance().beforInsert(newRetailers);

            // verify addError was applied
            System.assertEquals(true, acc.getErrors().size() > 0, 'Error should be added when no plan exists');

            Test.stopTest();
        }
    }

    @isTest
    static void testBeforeInsert_WithCheckIn() {
        User testUser = [SELECT Id FROM User WHERE Alias = 'testuser'];

        System.runAs(testUser) {
            // create today's check-in
            Day_Visit_Plan__c plan = new Day_Visit_Plan__c(Check_In_Date_Time__c = System.now());
            insert plan;

            Test.startTest();

            Account acc = new Account(Name = 'Retailer With Plan', Type = 'Retailer');
            List<Account> newRetailers = new List<Account>{ acc };

            // explicitly call handler
            TriggerOnRetailerHandler.getInstance().beforInsert(newRetailers);

            // this time, no error should be present
            System.assertEquals(0, acc.getErrors().size(), 'No error expected when check-in exists');

            Test.stopTest();
        }
    }

    @isTest
    static void testAfterInsert_NoCheckIn() {
        User testUser = [SELECT Id FROM User WHERE Alias = 'testuser'];

        System.runAs(testUser) {
            Account acc = new Account(Name = 'Retailer After Insert No Plan', Type = 'Retailer', BillingState = 'Karnataka', BillingCountry = 'India');
            insert acc;
            
            Test.startTest();
            
            List<Account> retailers = new List<Account>{acc};
            TriggerOnRetailerHandler handler = new TriggerOnRetailerHandler();
            handler.afterInsert(retailers);

            Test.stopTest();
        }
    }

    @isTest
    static void testAfterInsert_WithCheckIn() {
        User testUser = [SELECT Id FROM User WHERE Alias = 'testuser'];

        System.runAs(testUser) {
            Day_Visit_Plan__c plan = new Day_Visit_Plan__c(Check_In_Date_Time__c = System.now());
            insert plan;

            Account acc = new Account(Name = 'Retailer After Insert With Plan', Type = 'Retailer', BillingState = 'Karnataka', BillingCountry = 'India');
            insert acc;
            
            Test.startTest();

            List<Account> newRetailersList = new List<Account>();
            newRetailersList.add(acc);
            
            TriggerOnRetailerHandler handler = TriggerOnRetailerHandler.getInstance();
            handler.afterInsert(newRetailersList);

            Test.stopTest();
        }
    }
}