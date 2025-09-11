/**
* Author: Indu C R
*/

@IsTest
private class PlotFertilizerParameterRecordsUnitTest {

    private static Trial__c createTrial(String typeVal) {
        Trial__c trial = new Trial__c(
            Type__c = typeVal,
            Land_Size_UOM__c = 'Kg/acre',
            Start_Date__c    = Date.today(),
            Crop__c          = 'Rice',
            Land_Size__c     = 1
        );
        insert trial;
        return trial;
    }

    private static Trial_Usage__c createTrialUsage(Trial__c trial, Date dateVal) {
        Trial_Usage__c tu = new Trial_Usage__c(
            Trial__c = trial.Id,
            Record_Date__c = dateVal
        );
        insert tu;
        return tu;
    }

    @IsTest
    static void testGetTrialPlotData_KVKType() {
        Trial__c trial = createTrial('Government');

        Plot_Treatment__c plot = new Plot_Treatment__c(
            Name = 'Farmland Plot',
            Type__c = 'Farmland'
        );
        insert plot;

        Fertilizer__c fert = new Fertilizer__c(Name = 'Fert A', Type__c = 'Biofertilizer');
        insert fert;

        Parameter__c param = new Parameter__c(Name = 'Param A');
        insert param;

        Trial_Usage__c tu = createTrialUsage(trial, Date.today());

        Plot_Fertilizer_Application__c fa = new Plot_Fertilizer_Application__c(
            Plot_Treatment__c = plot.Id,
            Fertilizer__c = fert.Id,
            Trial_Usage__c = tu.Id,
            Application_Rate__c = 10,
            Application_UOM__c = 'kg/ha',
            MRP_Quantity__c = 5,
            MRP_UOM__c = 'Rs/Bag'
        );
        insert fa;

        Plot_Parameter_Application__c pa = new Plot_Parameter_Application__c(
            Plot_Treatment__c = plot.Id,
            Parameter__c = param.Id,
            Trial_Usage__c = tu.Id,
            Application_Rate__c = 20
        );
        insert pa;

        Test.startTest();
        PlotFertilizerParameterRecords_contrlr.TrialPlotDataWrapper result =
            PlotFertilizerParameterRecords_contrlr.getTrialPlotData(trial.Id);
        Test.stopTest();
    }

    @IsTest
    static void testGetTrialPlotData_OtherType() {
        Trial__c trial = createTrial('Government');
        // No Trial_Usage__c created
        Test.startTest();
        PlotFertilizerParameterRecords_contrlr.TrialPlotDataWrapper result =
            PlotFertilizerParameterRecords_contrlr.getTrialPlotData(trial.Id);
        Test.stopTest();
    }

    @IsTest
    static void testSaveFertilizerApplications_and_NullCheck() {
        // Null & empty should not error
        PlotFertilizerParameterRecords_contrlr.saveFertilizerApplications(null);
        PlotFertilizerParameterRecords_contrlr.saveFertilizerApplications(new List<Plot_Fertilizer_Application__c>());

        Trial__c trial = createTrial('Government');
        Trial_Usage__c tu = createTrialUsage(trial, Date.today());

        Plot_Treatment__c plot = new Plot_Treatment__c(Name = 'Farmland', Type__c = 'Farmland');
        insert plot;

        Fertilizer__c fert = new Fertilizer__c(Name = 'Fert X', Type__c = 'Biofertilizer');
        insert fert;

        Plot_Fertilizer_Application__c fa = new Plot_Fertilizer_Application__c(
            Plot_Treatment__c = plot.Id,
            Fertilizer__c = fert.Id,
            Trial_Usage__c = tu.Id,
            Application_Rate__c = 50
        );

        Test.startTest();
        PlotFertilizerParameterRecords_contrlr.saveFertilizerApplications(new List<Plot_Fertilizer_Application__c>{fa});
        Test.stopTest();
    }

    @IsTest
    static void testSaveParameterApplications_and_NullCheck() {
        // Null & empty should not error
        PlotFertilizerParameterRecords_contrlr.saveParameterApplications(null);
        PlotFertilizerParameterRecords_contrlr.saveParameterApplications(new List<Plot_Parameter_Application__c>());

        Trial__c trial = createTrial('Government');
        Trial_Usage__c tu = createTrialUsage(trial, Date.today());

        Plot_Treatment__c plot = new Plot_Treatment__c(Name = 'Farmland', Type__c = 'Farmland');
        insert plot;

        Parameter__c param = new Parameter__c(Name = 'Param X');
        insert param;

        Plot_Parameter_Application__c pa = new Plot_Parameter_Application__c(
            Plot_Treatment__c = plot.Id,
            Parameter__c = param.Id,
            Trial_Usage__c = tu.Id,
            Application_Rate__c = 15
        );

        Test.startTest();
        PlotFertilizerParameterRecords_contrlr.saveParameterApplications(new List<Plot_Parameter_Application__c>{pa});
        Test.stopTest();
    }

    @IsTest
    static void testCreateTrialUsage_success() {
        Trial__c trial = createTrial('Government');

        Test.startTest();
        Id tuId = PlotFertilizerParameterRecords_contrlr.createTrialUsage(trial.Id, Date.today());
        Test.stopTest();
    }

    @IsTest
    static void testCreateTrialUsage_duplicate() {
        Trial__c trial = createTrial('Government');
        createTrialUsage(trial, Date.today());

        Boolean exceptionThrown = false;
        try {
            Test.startTest();
            PlotFertilizerParameterRecords_contrlr.createTrialUsage(trial.Id, Date.today());
            Test.stopTest();
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
    }

    @IsTest
    static void testCreateTrialUsage_nullTrialId() {
        Boolean exceptionThrown = false;
        try {
            PlotFertilizerParameterRecords_contrlr.createTrialUsage(null, Date.today());
        } catch (AuraHandledException e) {
            exceptionThrown = true;
        }
    }
}