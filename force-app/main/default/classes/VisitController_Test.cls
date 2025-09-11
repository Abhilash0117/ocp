@isTest
private class VisitController_Test {

    static User createTestUser() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User u = new User(
            Alias = 'tuser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'Asia/Kolkata',
            UserName = 'testuser' + DateTime.now().getTime() + '@example.com'
        );
        insert u;
        return u;
    }

    static Day_Visit_Plan__c setupDayVisitPlan(Id userId) {
        Day_Visit_Plan__c plan = new Day_Visit_Plan__c(
            User__c = userId,
            Check_In_Date_Time__c = System.now().addHours(-1)
        );
        insert plan;
        return plan;
    }

    static Event createUnlinkedEvent() {
        Event evt = new Event(
            Subject = 'Test Event',
            StartDateTime = System.now(),
            EndDateTime = System.now().addHours(1)
        );
        insert evt;
        return evt;
    }

    static Farmer__c createTestFarmer() {
        Farmer__c farmer = new Farmer__c(
            Name = 'Test Farmer',
            Punch_In_Done_for_the_Day__c = false,
            Punch_Out_Done_for_the_Day__c = false,
            Address__StateCode__s = 'KA',
            Source__c ='KRISHITANTRA'
        );
        insert farmer;
        return farmer;
    }

    static Account createTestRetailer() {
        Account retailer = new Account(
            Name = 'Test Retailer',
            Punch_In_Done_for_the_Day__c = false,
            Punch_Out_Done_for_the_Day__c = false,
            BillingState = 'Karnataka',
            BillingCountry = 'India'
        );
        insert retailer;
        return retailer;
    }

    @isTest
    static void testCreateVisitSuccess() {
        User u = createTestUser();
        System.runAs(u) {
            setupDayVisitPlan(u.Id);
            Event evt = createUnlinkedEvent();

            Test.startTest();
            Visit__c visit = VisitController.createVisitForToday(evt.Id, 12.9716, 77.5946);
            Test.stopTest();
        }
    }

    @isTest
    static void testCreateVisitAlreadyExists() {
        User u = createTestUser();
        System.runAs(u) {
            Day_Visit_Plan__c plan = setupDayVisitPlan(u.Id);

            Visit__c existingVisit = new Visit__c(
                Day_Visit_Plan__c = plan.Id,
                Punch_In_Date_Time__c = System.now()
            );
            insert existingVisit;

            Test.startTest();
            try {
                VisitController.createVisitForToday(null, 10.0, 20.0);
            } catch (AuraHandledException ex) {
            }
            Test.stopTest();
        }
    }

    @isTest
    static void testCreateVisitNoDayVisitPlan() {
        User u = createTestUser();
        System.runAs(u) {
            Test.startTest();
            try {
                VisitController.createVisitForToday(null, 10.0, 20.0);
            } catch (AuraHandledException ex) {
            }
            Test.stopTest();
        }
    }

    @isTest
    static void testCreateVisitWithEventAlreadyLinked() {
        User u = createTestUser();
        System.runAs(u) {
            Day_Visit_Plan__c plan = setupDayVisitPlan(u.Id);

            Visit__c visit = new Visit__c(
                Day_Visit_Plan__c = plan.Id,
                Punch_In_Date_Time__c = System.now()
            );
            insert visit;

            Event evt = new Event(
                Subject = 'Test Event Linked',
                StartDateTime = System.now(),
                EndDateTime = System.now().addHours(1),
                WhatId = visit.Id
            );
            insert evt;

            Test.startTest();
            try {
                VisitController.createVisitForToday(evt.Id, 10.0, 20.0);
            } catch (AuraHandledException ex) {
            }
            Test.stopTest();
        }
    }

    @isTest
    static void testCheckoutVisitSuccess() {
        User u = createTestUser();
        System.runAs(u) {
            Day_Visit_Plan__c plan = setupDayVisitPlan(u.Id);

            Visit__c visit = new Visit__c(
                Day_Visit_Plan__c = plan.Id,
                Punch_In_Date_Time__c = System.now()
            );
            insert visit;

            Test.startTest();
            VisitController.checkoutVisit(visit.Id, 28.7041, 77.1025);
            Test.stopTest();
        }
    }

    @isTest
    static void testCheckoutAlreadyPunchedOut() {
        User u = createTestUser();
        System.runAs(u) {
            Day_Visit_Plan__c plan = setupDayVisitPlan(u.Id);

            Visit__c visit = new Visit__c(
                Day_Visit_Plan__c = plan.Id,
                Punch_In_Date_Time__c = System.now(),
                Punch_Out_Date_Time__c = System.now()
            );
            insert visit;

            Test.startTest();
            try {
                VisitController.checkoutVisit(visit.Id, 10.0, 20.0);
            } catch (AuraHandledException ex) {
            }
            Test.stopTest();
        }
    }

    @isTest
    static void testGetObjectApiName() {
        Farmer__c farmer = createTestFarmer();
        
        Test.startTest();
        String objectName = VisitController.getObjectApiName(farmer.Id);
        Test.stopTest();
    }

    @isTest
    static void testCreateVisitForFarmer() {
        User u = createTestUser();
        System.runAs(u) {
            Day_Visit_Plan__c plan = setupDayVisitPlan(u.Id);
            Farmer__c farmer = createTestFarmer();

            Test.startTest();
            Visit__c visit = VisitController.createVisitForFarmerRetailer(farmer.Id, 12.9716, 77.5946);
            Test.stopTest();
        }
    }

    @isTest
    static void testCreateVisitForRetailer() {
        User u = createTestUser();
        System.runAs(u) {
            Day_Visit_Plan__c plan = setupDayVisitPlan(u.Id);
            Account retailer = createTestRetailer();

            Test.startTest();
            Visit__c visit = VisitController.createVisitForFarmerRetailer(retailer.Id, 12.9716, 77.5946);
            Test.stopTest();
        }
    }

    @isTest
    static void testCreateVisitForUnsupportedObject() {
        User u = createTestUser();
        System.runAs(u) {
            setupDayVisitPlan(u.Id);
            Event evt = createUnlinkedEvent();

            Test.startTest();
            try {
                VisitController.createVisitForFarmerRetailer(evt.Id, 12.9716, 77.5946);
            } catch (AuraHandledException ex) {
            }
            Test.stopTest();
        }
    }

    @isTest
    static void testCheckoutVisitForFarmer() {
        User u = createTestUser();
        System.runAs(u) {
            Day_Visit_Plan__c plan = setupDayVisitPlan(u.Id);
            Farmer__c farmer = createTestFarmer();

            Visit__c visit = new Visit__c(
                Day_Visit_Plan__c = plan.Id,
                Farmer__c = farmer.Id,
                Punch_In_Date_Time__c = System.now()
            );
            insert visit;

            Test.startTest();
            VisitController.checkoutVisitForFarmerRetailer(farmer.Id, 28.7041, 77.1025);
            Test.stopTest();
        }
    }

    @isTest
    static void testCheckoutVisitForRetailer() {
        User u = createTestUser();
        System.runAs(u) {
            Day_Visit_Plan__c plan = setupDayVisitPlan(u.Id);
            Account retailer = createTestRetailer();

            Visit__c visit = new Visit__c(
                Day_Visit_Plan__c = plan.Id,
                Retailer__c = retailer.Id,
                Punch_In_Date_Time__c = System.now()
            );
            insert visit;

            Test.startTest();
            VisitController.checkoutVisitForFarmerRetailer(retailer.Id, 28.7041, 77.1025);
            Test.stopTest();
        }
    }

    @isTest
    static void testCheckoutVisitAlreadyPunchedOutForFarmer() {
        User u = createTestUser();
        System.runAs(u) {
            Day_Visit_Plan__c plan = setupDayVisitPlan(u.Id);
            Farmer__c farmer = createTestFarmer();

            Visit__c visit = new Visit__c(
                Day_Visit_Plan__c = plan.Id,
                Farmer__c = farmer.Id,
                Punch_In_Date_Time__c = System.now(),
                Punch_Out_Date_Time__c = System.now()
            );
            insert visit;

            Test.startTest();
            try {
                VisitController.checkoutVisitForFarmerRetailer(farmer.Id, 28.7041, 77.1025);
            } catch (AuraHandledException ex) {
            }
            Test.stopTest();
        }
    }

    @isTest
    static void testCheckoutVisitNoVisitFound() {
        User u = createTestUser();
        System.runAs(u) {
            Farmer__c farmer = createTestFarmer();

            Test.startTest();
            try {
                VisitController.checkoutVisitForFarmerRetailer(farmer.Id, 28.7041, 77.1025);
            } catch (AuraHandledException ex) {
            }
            Test.stopTest();
        }
    }

    @isTest
    static void testCreateVisitForFarmerNoDayVisitPlan() {
        User u = createTestUser();
        System.runAs(u) {
            Farmer__c farmer = createTestFarmer();

            Test.startTest();
            try {
                VisitController.createVisitForFarmerRetailer(farmer.Id, 12.9716, 77.5946);
            } catch (AuraHandledException ex) {
            }
            Test.stopTest();
        }
    }
}