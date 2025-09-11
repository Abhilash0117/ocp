/**
* Author: Indu C R
*/

@IsTest
private class FertilizerControllerTest {
 
    private static Fertilizer__c createFertilizer(String name, String type) {
        Fertilizer__c fert = new Fertilizer__c(
            Name = name,
            Type__c = type
        );
        insert fert;
        return fert;
    }
    private static Day_Visit_Plan__c createDayVisitPlan() {
        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c(
            Check_In_Date_Time__c = System.now()
        );
        insert dvp;
        return dvp;
    }
    private static Visit__c createVisitPlan(Id dvpId) {
        Visit__C vp = new Visit__c(
            Day_Visit_Plan__c = dvpId
        );
        insert vp;
        return vp;
    }
 
    private static Farmer__c createFarmer() {
        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c(
            Check_In_Date_Time__c = System.now()
        );
        insert dvp;
    
        Visit__c visit = new Visit__c(
            Day_Visit_Plan__c = dvp.Id
        );
        insert visit;
        
        Farmer__c farmer = new Farmer__c(
            Visit__c = visit.Id,
            Name = 'Test Farmer',
            Crop_Grown_During_Rabi1__c = 'Wheat',
            Crop_Grown_During_Kharif1__c = 'Rice',
            Address__StateCode__s = 'KA'
        );
        insert farmer;
        return farmer;
    }
 
    private static Account createAccount() {
        Account acc = new Account(
            Name = 'Test Dealer',
            BillingState = 'Karnataka',
            BillingCountry = 'India'   
        );
        insert acc;
        return acc;
    }
 
    private static Fertilizer_Usage__c createUsage(Fertilizer__c fert, Id parentId, String objectType, String season, String crop) {
        Fertilizer_Usage__c usage = new Fertilizer_Usage__c(
            Fertilizer__c = fert.Id,
            Season__c = season,
            Crop_Grown__c = crop,
            Consumption_Quantity__c = '10',  
            Consumption_UOM__c = 'Kg',
            MRP_Quantity__c = '20',          
            MRP_UOM__c = 'Kg',
            Dealer_Margin_Quantity__c = '2', 
            Margin_UOM__c = 'Kg',
            Annual_Traded_Vol_Kg_Quantity__c = '50', 
            Current_Stock__c = '5',           
            Current_Stock_UOM__c = 'Kg',
            Feedback__c = 'Good',
            Annual_Traded_UOM__c = 'Kg'
        );
        if (objectType == 'Farmer__c') {
            usage.Farmer__c = parentId;
        } else {
            usage.Account__c = parentId;
        }
        insert usage;
        return usage;
    }
 
    @IsTest
    static void testGetOtherFertilizerIds() {
        Fertilizer__c f1 = createFertilizer('Other(Primary)', 'Biofertilizer');
        Fertilizer__c f2 = createFertilizer('Other(Secondary)', 'Biofertilizer');
        Fertilizer__c f3 = createFertilizer('Other(Biofertilizer)', 'Biofertilizer');
 
        Test.startTest();
        Map<String, Id> result = FertilizerController.getOtherFertilizerIds();
        Test.stopTest();
    }
 
    @IsTest
    static void testGetFertilizersWithUsageForFarmer() {
        Fertilizer__c f1 = createFertilizer('Urea', 'Biofertilizer');
        Fertilizer__c f2 = createFertilizer('DAP', 'Biofertilizer');
        Farmer__c farmer = createFarmer();
        Fertilizer_Usage__c usage = createUsage(f1, farmer.Id, 'Farmer__c', 'Rabi', 'Wheat');
 
        Test.startTest();
        List<FertilizerController.FertilizerUsageWrapper> result =
            FertilizerController.getFertilizersWithUsage(farmer.Id, 'Farmer__c', 'Rabi', 'Wheat');
        Test.stopTest();
    }
 
    @IsTest
    static void testGetFertilizersWithUsageForAccount() {
        Fertilizer__c f1 = createFertilizer('SSP', 'Biofertilizer');
        
        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c(
            Check_In_Date_Time__c = System.now()
        );
        insert dvp;
                
        Account acc = createAccount();
        
        Fertilizer_Usage__c usage = createUsage(f1, acc.Id, 'Account', 'Kharif', 'Rice');
 
        Test.startTest();
        List<FertilizerController.FertilizerUsageWrapper> result =
            FertilizerController.getFertilizersWithUsage(acc.Id, 'Account', 'Kharif', 'Rice');
        Test.stopTest();
    }
 
    @IsTest
    static void testGetFertilizersWithUsageNoRecordId() {
        Fertilizer__c f1 = createFertilizer('NPK', 'Biofertilizer');
        Test.startTest();
        List<FertilizerController.FertilizerUsageWrapper> result =
            FertilizerController.getFertilizersWithUsage(null, null, null, null);
        Test.stopTest();
    }
 
    @IsTest
    static void testGetFarmlandCropInfo() {
        Farmer__c farmer = createFarmer();
 
        Test.startTest();
        Map<String, String> info = FertilizerController.getFarmlandCropInfo(farmer.Id);
        Test.stopTest();
    }
 
    @IsTest
    static void testGetFertilizerTypePicklistValues() {
        Test.startTest();
        List<String> values = FertilizerController.getFertilizerTypePicklistValues();
        Test.stopTest();
    }
 
    @IsTest
    static void testSaveFertilizerUsagesForFarmer() {
        Fertilizer__c fert = createFertilizer('Zinc', 'Biofertilizer');
        Farmer__c farmer = createFarmer();
 
        Fertilizer_Usage__c usage = new Fertilizer_Usage__c(
            Fertilizer__c = fert.Id,
            Biofertilizer_use_Name_and_quantity__c = 'Test Bio',
            Consumption_Quantity__c = '100',
            Consumption_UOM__c = 'Kg',
            Crop_Grown__c = 'Wheat'
        );
 
        Test.startTest();
        FertilizerController.saveFertilizerUsages(new List<Fertilizer_Usage__c>{ usage }, farmer.Id, 'Farmer__c', 'Wheat', 'Rabi');
        Test.stopTest();
    }
 
    @IsTest
    static void testSaveFertilizerUsagesForAccount() {
        Fertilizer__c fert = createFertilizer('Gypsum', 'Biofertilizer');
        
        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c(
            Check_In_Date_Time__c = System.now()
        );
        insert dvp;
        
        Account acc = createAccount();
         
        Fertilizer_Usage__c usage = new Fertilizer_Usage__c(
            Fertilizer__c = fert.Id,
            Consumption_Quantity__c = '50',
            Consumption_UOM__c = 'Kg',
            Crop_Grown__c = 'Rice'
        );
 
        Test.startTest();
        FertilizerController.saveFertilizerUsages(new List<Fertilizer_Usage__c>{ usage }, acc.Id, 'Account', 'Rice', 'Kharif');
        Test.stopTest();
    }
 
    @IsTest
    static void testSaveFertilizerUsagesWithInvalidObjectType() {
        Fertilizer__c fert = createFertilizer('Sulphur', 'Biofertilizer');
        Farmer__c farmer = createFarmer();
        Fertilizer_Usage__c usage = new Fertilizer_Usage__c(Fertilizer__c = fert.Id);
 
        Boolean exceptionThrown = false;
        try {
            Test.startTest();
            FertilizerController.saveFertilizerUsages(
                new List<Fertilizer_Usage__c>{ usage }, farmer.Id, 'InvalidType', 'Wheat', 'Rabi'
            );
            Test.stopTest();
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
    }
}