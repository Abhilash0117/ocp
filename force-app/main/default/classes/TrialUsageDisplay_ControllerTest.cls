@isTest
private class TrialUsageDisplay_ControllerTest {

    @isTest
    static void testGetAllPlotTreatments() {
        // Create Fertilizer and Parameter
        Fertilizer__c fert = new Fertilizer__c(Name = 'Urea', Type__c = 'Biofertilizer');
        insert fert;

        Parameter__c param = new Parameter__c(Name = 'pH');
        insert param;

        // Create Trial
        Trial__c trial = new Trial__c(
            Farmland__c = MasterDataTestClass_Test.farmerFarmlandCreation(),
        Start_Date__c = Date.newInstance(2020,3,20),
        Crop__c = 'Soybean',
        Land_Size__c = 9,
        Land_Size_UOM__c = 'Kg/acre'
        );
        insert trial;

        // Create Trial Usage
        Trial_Usage__c usage = new Trial_Usage__c(
           
            Trial__c = trial.Id,
            Record_Date__c = Date.today()
        );
        insert usage;

        // Create Plot Treatment (not strictly needed unless referenced in query filters)
        Plot_Treatment__c plotTreatment = new Plot_Treatment__c(Name = 'Treatment A');
        insert plotTreatment;

        // Create Fertilizer Application
        Plot_Fertilizer_Application__c fertApp = new Plot_Fertilizer_Application__c(
            Trial_Usage__c = usage.Id,
            Plot_Treatment__c = plotTreatment.Id,
            Fertilizer__c = fert.Id,
            Application_Rate__c = 50,
            Application_UOM__c = 'kg/ha',
            MRP_UOM__c = 'Rs/Bag',
            MRP_Quantity__c = 5
        );
        insert fertApp;

        // Create Parameter Application
        Plot_Parameter_Application__c paramApp = new Plot_Parameter_Application__c(
            Trial_Usage__c = usage.Id,
            Plot_Treatment__c = plotTreatment.Id,
            Parameter__c = param.Id,
            Application_Rate__c = 1.5
        );
        insert paramApp;

        Test.startTest();
        List<TrialUsageDisplay_Controller.PlotTreatmentWrapper> wrappers = 
            TrialUsageDisplay_Controller.getAllPlotTreatments(trial.Id);
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, wrappers, 'Returned list should not be null');
        System.assertEquals(1, wrappers.size(), 'There should be one wrapper for one usage record');

        TrialUsageDisplay_Controller.PlotTreatmentWrapper wrapper = wrappers[0];

        System.assertEquals(usage.Id, wrapper.treatmentId);
        //System.assertEquals(usage.Name, wrapper.treatmentName);
       // System.assertEquals(usage.Record_Date__c, wrapper.recordDate);
        System.assertEquals(true, wrapper.hasFertilizers, 'Wrapper should have fertilizer applications');
        System.assertEquals(true, wrapper.hasParameters, 'Wrapper should have parameter applications');
        System.assertEquals(1, wrapper.fertilizerApplications.size());
        System.assertEquals(1, wrapper.parameterApplications.size());
    }

    @isTest
    static void testGetAllPlotTreatments_NoApplications() {
        // Trial & usage without any applications
        Trial__c trial = new Trial__c(
        	 Farmland__c = MasterDataTestClass_Test.farmerFarmlandCreation(),
            Start_Date__c = Date.newInstance(2020,3,20),
            Crop__c = 'Soybean',
            Land_Size__c = 9,
            Land_Size_UOM__c = 'Kg/acre'
        );
        insert trial;

        Trial_Usage__c usage = new Trial_Usage__c(
            
            Trial__c = trial.Id,
            Record_Date__c = Date.today()
        );
        insert usage;

        Test.startTest();
        List<TrialUsageDisplay_Controller.PlotTreatmentWrapper> wrappers =
            TrialUsageDisplay_Controller.getAllPlotTreatments(trial.Id);
        Test.stopTest();

        System.assertEquals(1, wrappers.size(), 'One wrapper should still be returned');
        System.assertEquals(false, wrappers[0].hasFertilizers);
        System.assertEquals(false, wrappers[0].hasParameters);
        System.assertEquals(0, wrappers[0].fertilizerApplications.size());
        System.assertEquals(0, wrappers[0].parameterApplications.size());
    }
}