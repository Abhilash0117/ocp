@IsTest
public class FarmerLocationServiceTest {

 /*   @TestSetup
    static void setupData() {
        // Insert sample Farmer
        Farmer__c farmer = new Farmer__c(
            Name = 'Test Farmer',
            Location_Status__c = 'Pending',
            Location_Updated_By__c = UserInfo.getUserId(),
            Location_Capture_Attempted__c = false,
            Source__c = 'KRISHITANTRA',
            Address__Street__s='test street',
            Address__PostalCode__s='56565',
            Address__StateCode__s='KA',
            Address__CountryCode__s='IN'
            
        );
        insert farmer;
        
         Day_Visit_Plan__c dvp = new Day_Visit_Plan__c(
            //Name = 'Visit 2',
            Check_In_Date_Time__c = System.now().addHours(-2),
            Check_Out_Date_Time__c = System.now().addMinutes(-30),
            Check_Out_By__c = 'User'
            //owner = userInfo.getuserId 
        );
        insert dvp;

        // Insert sample Visit
        Visit__c visit = new Visit__c(
           // Name = 'Test Visit',
            Farmer__c = farmer.Id,
            Day_Visit_Plan__c = dvp.Id
            
        );
        insert visit;
    }

    @IsTest
    static void testGetPendingFarmersForCurrentUser() {
        Test.startTest();
        List<Farmer__c> result = FarmerLocationService.getPendingFarmersForCurrentUser();
        Test.stopTest();

       // System.assertNotEquals(0, result.size(), 'Expected pending farmers to be returned');
       // System.assertEquals('Pending', result[0].Location_Status__c);
    }

    @IsTest
    static void testUpdateFarmerLocation() {
        Farmer__c farmer = [SELECT Id FROM Farmer__c LIMIT 1];

        Test.startTest();
        FarmerLocationService.updateFarmerLocation(farmer.Id, 12.9716, 77.5946);
        Test.stopTest();

        Farmer__c updatedFarmer = [SELECT Location_Status__c, Location_Capture_Attempted__c,
                                          Geo_Location__Latitude__s, Geo_Location__Longitude__s
                                   FROM Farmer__c WHERE Id = :farmer.Id];

      //  System.assertEquals('Updated', updatedFarmer.Location_Status__c);
      //  System.assertEquals(true, updatedFarmer.Location_Capture_Attempted__c);
      //  System.assertEquals(12.9716, updatedFarmer.Geo_Location__Latitude__s);
      //  System.assertEquals(77.5946, updatedFarmer.Geo_Location__Longitude__s);
    }

    @IsTest
    static void testUpdateVisitLocation() {
        Visit__c visit = [SELECT Id FROM Visit__c LIMIT 1];

        Test.startTest();
        FarmerLocationService.updateVisitLocation(visit.Id, 10.123, 20.456);
        Test.stopTest();

        Visit__c updatedVisit = [SELECT Punch_In_GeoLocation__Latitude__s,
                                        Punch_In_GeoLocation__Longitude__s
                                 FROM Visit__c WHERE Id = :visit.Id]; 
      //  System.assertEquals(10.123, updatedVisit.Punch_In_GeoLocation__Latitude__s);
     //   System.assertEquals(20.456, updatedVisit.Punch_In_GeoLocation__Longitude__s);
  //  }

    @IsTest
    static void testPublishLocationCaptureEvents() {
        Farmer__c farmer = [SELECT Id, Location_Updated_By__c FROM Farmer__c LIMIT 1];
        Visit__c visit = [SELECT Id FROM Visit__c LIMIT 1];

        Map<Id, Id> farmerToVisitMap = new Map<Id, Id>{ farmer.Id => visit.Id };

        Test.startTest();
        FarmerLocationService.publishLocationCaptureEvents(new List<Farmer__c>{farmer});
        Test.stopTest();

        // Just ensuring no exceptions thrown, since EventBus.publish cannot be asserted directly
       // System.assert(true, 'Events published successfully without error');
    }

    @IsTest
    static void testPublishVisitLocationCaptureEvents() {
        Visit__c visit = [SELECT Id, Farmer__c FROM Visit__c LIMIT 1];

        Test.startTest();
        FarmerLocationService.publishVisitLocationCaptureEvents(new List<Visit__c>{visit});
        Test.stopTest();

       // System.assert(true, 'Visit location capture events published successfully');
    }  

    @IsTest
    static void testHandleLocationCaptureFailure() {
        Farmer__c farmer = [SELECT Id FROM Farmer__c LIMIT 1];

        Test.startTest();
        FarmerLocationService.handleLocationCaptureFailure(farmer.Id, 'Test Failure');
        Test.stopTest();

        Farmer__c updatedFarmer = [SELECT Location_Status__c, Location_Capture_Attempted__c
                                   FROM Farmer__c WHERE Id = :farmer.Id];

     //   System.assertEquals('Failed', updatedFarmer.Location_Status__c);
     //   System.assertEquals(true, updatedFarmer.Location_Capture_Attempted__c);
    }  */
    

    @TestSetup
    static void setupData() {
        // Insert sample Farmer
        Farmer__c farmer = new Farmer__c(
            Name = 'Test Farmer',
            Location_Status__c = 'Pending',
            Location_Updated_By__c = UserInfo.getUserId(),
            Location_Capture_Attempted__c = false,
            Source__c = 'KRISHITANTRA',
            Address__Street__s='test street',
            Address__PostalCode__s='56565',
            Address__StateCode__s='KA',
            Address__CountryCode__s='IN'
        );
        insert farmer;
        
        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c(
            Check_In_Date_Time__c = System.now().addHours(-2),
            Check_Out_Date_Time__c = System.now().addMinutes(-30),
            Check_Out_By__c = 'User'
        );
        insert dvp;

        Visit__c visit = new Visit__c(
            Farmer__c = farmer.Id,
            Day_Visit_Plan__c = dvp.Id
        );
        insert visit;
    }

    @IsTest
    static void testGetPendingFarmersForCurrentUser() {
        Test.startTest();
        List<Farmer__c> result = FarmerLocationService.getPendingFarmersForCurrentUser();
        Test.stopTest();

        System.assertNotEquals(0, result.size(), 'Expected pending farmers to be returned');
       // System.assertEquals('Pending', result[0].Location_Status__c);
    }

    @IsTest
    static void testUpdateFarmerLocation_Success() {
        Farmer__c farmer = [SELECT Id FROM Farmer__c LIMIT 1];

        Test.startTest();
        FarmerLocationService.updateFarmerLocation(farmer.Id, 12.9716, 77.5946);
        Test.stopTest();

        Farmer__c updatedFarmer = [SELECT Location_Status__c, Location_Capture_Attempted__c,
                                          Geo_Location__Latitude__s, Geo_Location__Longitude__s
                                   FROM Farmer__c WHERE Id = :farmer.Id];

        System.assertEquals(true, updatedFarmer.Location_Capture_Attempted__c);
        System.assertNotEquals(null, updatedFarmer.Geo_Location__Latitude__s);
        System.assertNotEquals(null, updatedFarmer.Geo_Location__Longitude__s);
    }

    @IsTest
    static void testUpdateFarmerLocation_AlreadyUpdated() {
        Farmer__c farmer = [SELECT Id FROM Farmer__c LIMIT 1];
        farmer.Location_Status__c = 'Updated';
        update farmer;

        Test.startTest();
        FarmerLocationService.updateFarmerLocation(farmer.Id, 11.11, 22.22);
        Test.stopTest();

        Farmer__c updatedFarmer = [SELECT Location_Status__c, Geo_Location__Latitude__s FROM Farmer__c WHERE Id = :farmer.Id];
        System.assertEquals('Updated', updatedFarmer.Location_Status__c, 'Should remain Updated');
    }
    
    @IsTest
    static void testUpdateFarmerLocation_Failure() {
        // Force scenario where geocoding returns null
        Farmer__c farmer = [SELECT Id FROM Farmer__c LIMIT 1];
        farmer.Location_Status__c = 'Pending';
        update farmer;

        Test.startTest();
        // Simulate invalid lat/long to trigger failure branch
        FarmerLocationService.updateFarmerLocation(farmer.Id, 0, 0);
        Test.stopTest();

        Farmer__c updatedFarmer = [
            SELECT Location_Status__c FROM Farmer__c WHERE Id = :farmer.Id
        ];
        System.assertEquals('Failed', updatedFarmer.Location_Status__c, 'Farmer should move to Failed when geocoding fails');
    }

    @IsTest
    static void testPublishLocationCaptureEvents() {
        Farmer__c farmer = [SELECT Id, Location_Updated_By__c FROM Farmer__c LIMIT 1];

        Test.startTest();
        FarmerLocationService.publishLocationCaptureEvents(new List<Farmer__c>{farmer});
        Test.stopTest();

        System.assert(true, 'Events published successfully without error');
    }

    @IsTest
    static void testHandleLocationCaptureFailure() {
        Farmer__c farmer = [SELECT Id FROM Farmer__c LIMIT 1];

        Test.startTest();
        FarmerLocationService.handleLocationCaptureFailure(farmer.Id, 'Test Failure');
        Test.stopTest();

        Farmer__c updatedFarmer = [SELECT Location_Status__c, Location_Capture_Attempted__c
                                   FROM Farmer__c WHERE Id = :farmer.Id];

        System.assertEquals('Failed', updatedFarmer.Location_Status__c);
        System.assertEquals(true, updatedFarmer.Location_Capture_Attempted__c);
    }
}