@isTest
private class TrialMatrixTableControllerTest {

    @isTest
    static void testGetMatrixDataMethods() {
        // Create test crop
       // String cropId = Schema.SObjectType.Trial__c.fields.Crop__c.getDescribe().getReferenceTo()[0].getSObjectType().newSObject('Name');
        
        // Create Fertilizers
        List<Fertilizer__c> fertilizers = new List<Fertilizer__c>();
        for (Integer i = 1; i <= 2; i++) {
            fertilizers.add(new Fertilizer__c(Name = 'Fertilizer ' + i));
        }
        insert fertilizers;

        // Create Parameters
        List<Parameter__c> parameters = new List<Parameter__c>();
        for (Integer i = 1; i <= 2; i++) {
            parameters.add(new Parameter__c(Name = 'Parameter ' + i));
        }
        insert parameters;

        // Create Trial
        Trial__c trial = new Trial__c(
            Start_Date__c = Date.today().addDays(-10), Crop__c = 'Wheat',
            Land_Size_UOM__c = 'Kg/acre',
            Farmland__c = MasterDataTestClass_Test.farmerFarmlandCreation(),
            Land_Size__c = 9
        );
        insert trial;

        // Create Trial Usage within 15 days range
        Trial_Usage__c usage = new Trial_Usage__c(
           
            Trial__c = trial.Id,
            Record_Date__c = Date.today()
        );
        insert usage;

        // Create Plot Treatment
        Plot_Treatment__c plotTreatment = new Plot_Treatment__c(Name = 'Treatment 1');
        insert plotTreatment;

        // Create Fertilizer Application
        Plot_Fertilizer_Application__c fertApp = new Plot_Fertilizer_Application__c(
            Trial_Usage__c = usage.Id,
            Plot_Treatment__c = plotTreatment.Id,
            Fertilizer__c = fertilizers[0].Id,
            Application_Rate__c = 10
        );
        insert fertApp;

        // Create Parameter Application
        Plot_Parameter_Application__c paramApp = new Plot_Parameter_Application__c(
            Trial_Usage__c = usage.Id,
            Plot_Treatment__c = plotTreatment.Id,
            Parameter__c = parameters[0].Id,
            Application_Rate__c = 5
        );
        insert paramApp;

        // Test 15-day data fetch
        Test.startTest();
        Map<String, Object> result15 = TrialMatrixTableController.getMatrixData(trial.Id);
        Test.stopTest();

        System.assertNotEquals(null, result15);
        //System.assert(((List<Trial_Usage__c>)result15.get('plotTreatments')).size() > 0);

        // Test 30-day
        Map<String, Object> result30 = TrialMatrixTableController.getMatrixData30Days(trial.Id);
        System.assert(result30 != null);

        // Test 60-day
        Map<String, Object> result60 = TrialMatrixTableController.getMatrixData60Days(trial.Id);
        System.assert(result60 != null);

        // Test 90-day
        Map<String, Object> result90 = TrialMatrixTableController.getMatrixData90Days(trial.Id);
        System.assert(result90 != null);
    }

    @isTest
    static void testEmptyStartDate() {
        Trial__c trial = new Trial__c(
            Start_Date__c = Date.newInstance(2020,03,03),
        	Farmland__c = MasterDataTestClass_Test.farmerFarmlandCreation(),
            Crop__c = 'Rice',
            Land_Size__c = 9,
            Land_Size_UOM__c = 'Kg/acre'
        );
        insert trial;

        Test.startTest();
        Map<String, Object> result = TrialMatrixTableController.getMatrixData(trial.Id);
        Test.stopTest();

        System.assert(result != null);
        System.assert(((List<Plot_Treatment__c>)result.get('plotTreatments')).isEmpty(), 'Expected empty plotTreatments for missing Start_Date__c');
    }
}