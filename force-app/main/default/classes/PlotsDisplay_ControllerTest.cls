/**
* Author: Indu C R
*/

@IsTest
private class PlotsDisplay_ControllerTest {

    private static Trial__c createTrial() {
        Trial__c t = new Trial__c(
            Type__c = 'Government',
            Land_Size_UOM__c = 'Kg/acre',
            Start_Date__c = Date.today(),
            Crop__c = 'Wheat',
            Land_Size__c = 1
        );
        insert t;
        return t;
    }

    private static Trial_Usage__c createTrialUsage(Id trialId) {
        Trial_Usage__c tu = new Trial_Usage__c(
            Trial__c = trialId,
            Record_Date__c = Date.today()
        );
        insert tu;
        return tu;
    }

    @IsTest
    static void testGetAllPlotTreatments_withData() {
        // Setup Trial + TrialUsage
        Trial__c trial = createTrial();
        Trial_Usage__c usage = createTrialUsage(trial.Id);

        // Create Plot Treatment
        Plot_Treatment__c plot = new Plot_Treatment__c(Name = 'Plot 1', Type__c = 'Government');
        insert plot;

        // Create Fertilizer
        Fertilizer__c fert = new Fertilizer__c(Name = 'Urea', Type__c = 'Biofertilizer');
        insert fert;

        // Create Parameter
        Parameter__c param = new Parameter__c(Name = 'pH');
        insert param;

        // Fertilizer Application
        Plot_Fertilizer_Application__c fertApp = new Plot_Fertilizer_Application__c(
            Trial_Usage__c = usage.Id,
            Plot_Treatment__c = plot.Id,
            Fertilizer__c = fert.Id,
            Application_Rate__c = 10,
            Application_UOM__c = 'kg/ha',
            MRP_Quantity__c = 100,
            MRP_UOM__c = 'Rs/Bag'
        );
        insert fertApp;

        // Parameter Application
        Plot_Parameter_Application__c paramApp = new Plot_Parameter_Application__c(
            Trial_Usage__c = usage.Id,
            Plot_Treatment__c = plot.Id,
            Parameter__c = param.Id,
            Application_Rate__c = 20
        );
        insert paramApp;

        Test.startTest();
        List<PlotsDisplay_Controller.PlotTreatmentWrapper> results =
            PlotsDisplay_Controller.getAllPlotTreatments(usage.Id);
        Test.stopTest();
    }

    @IsTest
    static void testGetAllPlotTreatments_noData() {
        Trial__c trial = createTrial();
        Trial_Usage__c usage = createTrialUsage(trial.Id);

        Test.startTest();
        List<PlotsDisplay_Controller.PlotTreatmentWrapper> results =
            PlotsDisplay_Controller.getAllPlotTreatments(usage.Id);
        Test.stopTest();
    }

    @IsTest
    static void testGetAllPlotTreatments_exception() {
        Test.startTest();
        // Passing invalid Id (not existing TrialUsage)
        List<PlotsDisplay_Controller.PlotTreatmentWrapper> results =
            PlotsDisplay_Controller.getAllPlotTreatments('001000000000000AAA');
        Test.stopTest();
    }
}