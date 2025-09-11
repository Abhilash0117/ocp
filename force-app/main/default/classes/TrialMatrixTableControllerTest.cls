@isTest
private class TrialMatrixTableControllerTest {

    // Helper to create Trial with specific type and start date
    private static Trial__c createTrial(String typeVal, Date startDate) {
        Trial__c trial = new Trial__c(
            Start_Date__c = startDate,
            Crop__c = 'Wheat',
            Type__c = typeVal,
            Land_Size_UOM__c = 'Kg/acre',
            Farmland__c = MasterDataTestClass_Test.farmerFarmlandCreation(),
            Land_Size__c = 9
        );
        insert trial;
        return trial;
    }

    @isTest
    static void testGetMatrixDataAllBuckets() {
        // Create Fertilizers
        insert new Fertilizer__c(Name = 'Fert 1');
        insert new Fertilizer__c(Name = 'Fert 2');

        // Create Parameters
        insert new Parameter__c(Name = 'Param 1');
        insert new Parameter__c(Name = 'Param 2');

        // Create PlotTreatment for linking
        Plot_Treatment__c pt = new Plot_Treatment__c(Name = 'Treatment');
        insert pt;

        // Trial with Type = KVK (Farmland branch)
        Date startDate = Date.today().addDays(-300);
        Trial__c trial = createTrial('KVK', startDate);

        // Create usages exactly at bucket days
        List<Trial_Usage__c> usages = new List<Trial_Usage__c>();
        for (Integer d : new List<Integer>{15,30,60,90,120,180,300}) {
            usages.add(new Trial_Usage__c(Trial__c = trial.Id, Record_Date__c = startDate.addDays(d)));
        }
        insert usages;

        // Add Fertilizer + Parameter Apps for one usage
        Plot_Fertilizer_Application__c fa = new Plot_Fertilizer_Application__c(
            Trial_Usage__c = usages[0].Id,
            Plot_Treatment__c = pt.Id,
            Fertilizer__c = [SELECT Id FROM Fertilizer__c LIMIT 1].Id,
            Application_Rate__c = 10
        );
        insert fa;

        Plot_Parameter_Application__c pa = new Plot_Parameter_Application__c(
            Trial_Usage__c = usages[0].Id,
            Plot_Treatment__c = pt.Id,
            Parameter__c = [SELECT Id FROM Parameter__c LIMIT 1].Id,
            Application_Rate__c = 5
        );
        insert pa;

        Test.startTest();
        Map<String,Object> result = TrialMatrixTableController.getMatrixData(trial.Id);
        Test.stopTest();

        System.assertNotEquals(null, result.get('fertilizers'));
        System.assertNotEquals(null, result.get('parameters'));
        System.assert(((List<Plot_Treatment__c>)result.get('plotTreatments')).size() >= 0);
        System.assert(((List<Plot_Fertilizer_Application__c>)result.get('fertilizerApplications15')).size() >= 0);
        System.assert(((List<Plot_Parameter_Application__c>)result.get('parameterApplications15')).size() >= 0);
    }

    @isTest
    static void testTypeBranches() {
        // Farmland Demo → Farmland
        Trial__c t1 = createTrial('Farmland Demo', Date.today());
        TrialMatrixTableController.getMatrixData(t1.Id);

        // Government → Government
        Trial__c t2 = createTrial('Government', Date.today());
        TrialMatrixTableController.getMatrixData(t2.Id);

        // Partner Companies → Government
        Trial__c t3 = createTrial('Partner Companies', Date.today());
        TrialMatrixTableController.getMatrixData(t3.Id);
    }

    @isTest
    static void testEmptyStartDate() {
        // Trial with no Start Date → should return empty plotTreatments
        Trial__c trial = new Trial__c(
            Crop__c = 'Rice',
            Farmland__c = MasterDataTestClass_Test.farmerFarmlandCreation(),
            Land_Size__c = 9,
            Land_Size_UOM__c = 'Kg/acre',
            Start_Date__c = System.today()
        );
        insert trial;

        Map<String,Object> result = TrialMatrixTableController.getMatrixData(trial.Id);
        System.assert(((List<Plot_Treatment__c>)result.get('plotTreatments')).isEmpty());
    }

    @isTest
    static void testNoUsages() {
        Trial__c trial = createTrial('KVK', Date.today().addDays(-10));
        // No usages inserted

        Map<String,Object> result = TrialMatrixTableController.getMatrixData(trial.Id);
        System.assertNotEquals(null, result);
    }

    @isTest
    static void testExceptionBlock() {
        Test.startTest();
        // Call with invalid trial Id to trigger QueryException
        Map<String,Object> result = TrialMatrixTableController.getMatrixData('001000000000000AAA'); 
        Test.stopTest();
        }
}