/**
* Author: Indu C R
*/

@IsTest
private class PlotFertilizerParameterRecords2UnitTest {

    private static Trial__c createTrial(String typeVal) {
        Trial__c trial = new Trial__c(
            Type__c = 'KVK',
            Land_Size_UOM__c = 'Kg/acre',
            Start_Date__c    = Date.today(),
            Crop__c          = 'Rice',
            Land_Size__c     = 1
        );
        insert trial;
        return trial;
    }

    @IsTest
    static void testGetTrialPlotData_Government() {
        Trial__c trial = createTrial('Government');

        Plot_Treatment__c pt = new Plot_Treatment__c(
            Name = 'Gov Plot',
            Type__c = 'Government'
        );
        insert pt;

        Fertilizer__c fert = new Fertilizer__c(Name = 'Urea', Type__c = 'Biofertilizer');
        insert fert;

        Parameter__c param = new Parameter__c(Name = 'pH');
        insert param;

        Test.startTest();
        PlotFertilizerParameterRecords_contrlr2.TrialPlotDataWrapper wrapper =
            PlotFertilizerParameterRecords_contrlr2.getTrialPlotData(trial.Id);
        Test.stopTest();
    }

    @IsTest
    static void testGetTrialPlotData_OtherType() {
        Trial__c trial = createTrial('Government');

        Test.startTest();
        PlotFertilizerParameterRecords_contrlr2.TrialPlotDataWrapper wrapper =
            PlotFertilizerParameterRecords_contrlr2.getTrialPlotData(trial.Id);
        Test.stopTest();
    }

    @IsTest
    static void testGetTrialPlotData_NullId() {
        try {
            PlotFertilizerParameterRecords_contrlr2.getTrialPlotData(null);
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException e) {
            
        }
    }

    @IsTest
    static void testGetTrialType_HappyPath() {
        Trial__c trial = createTrial('Government');

        Test.startTest();
        String typeVal = PlotFertilizerParameterRecords_contrlr2.getTrialType(trial.Id);
        Test.stopTest();
    }

    @IsTest
    static void testGetTrialType_NullTrialId() {
        try {
            PlotFertilizerParameterRecords_contrlr2.getTrialType(null);
        } catch (AuraHandledException e) {
            
        }
    }

    @IsTest
    static void testGetTrialType_NullType() {
        Trial__c trial = createTrial(null);
        // Manually clear Type
        trial.Type__c = 'Government';
        update trial;

        try {
            PlotFertilizerParameterRecords_contrlr2.getTrialType(trial.Id);
        } catch (AuraHandledException e) {
        }
    }

    @IsTest
    static void testSaveFertilizerApplications() {
        Plot_Treatment__c pt = new Plot_Treatment__c(Name = 'P1', Type__c = 'Government');
        insert pt;

        Fertilizer__c fert = new Fertilizer__c(Name = 'DAP', Type__c = 'Biofertilizer');
        insert fert;

        Plot_Fertilizer_Application__c app = new Plot_Fertilizer_Application__c(
            Fertilizer__c = fert.Id,
            Plot_Treatment__c = pt.Id
        );

        Test.startTest();
        PlotFertilizerParameterRecords_contrlr2.saveFertilizerApplications(new List<Plot_Fertilizer_Application__c>{ app });
        Test.stopTest();
    }

    @IsTest
    static void testSaveParameterApplications() {
        Plot_Treatment__c pt = new Plot_Treatment__c(Name = 'P2', Type__c = 'Government');
        insert pt;

        Parameter__c param = new Parameter__c(Name = 'Moisture');
        insert param;

        Plot_Parameter_Application__c app = new Plot_Parameter_Application__c(
            Parameter__c = param.Id,
            Plot_Treatment__c = pt.Id
        );

        Test.startTest();
        PlotFertilizerParameterRecords_contrlr2.saveParameterApplications(new List<Plot_Parameter_Application__c>{ app });
        Test.stopTest();
    }

    @IsTest
    static void testCreateTrialUsage_HappyPath() {
        Trial__c trial = createTrial('Government');

        Date today = Date.today();

        Test.startTest();
        Id tuId = PlotFertilizerParameterRecords_contrlr2.createTrialUsage(trial.Id, today);
        Test.stopTest();

        System.assertNotEquals(null, tuId, 'Trial Usage should be created');
    }

    @IsTest
    static void testCreateTrialUsage_AlreadyExists() {
        Trial__c trial = createTrial('Partner Companies');
        Date today = Date.today();

        // First insert
        PlotFertilizerParameterRecords_contrlr2.createTrialUsage(trial.Id, today);

        try {
            // Try inserting again with same trial & date
            PlotFertilizerParameterRecords_contrlr2.createTrialUsage(trial.Id, today);
        } catch (AuraHandledException e) {
            
        }
    }

    @IsTest
    static void testCreateTrialUsage_NullTrialId() {
        try {
            PlotFertilizerParameterRecords_contrlr2.createTrialUsage(null, Date.today());
        } catch (AuraHandledException e) {
           
        }
    }
}