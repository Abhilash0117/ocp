public with sharing class TrialMatrixTableController {

    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getMatrixData(Id trialId) {
        System.debug('➡ Entered getMatrixData with trialId=' + trialId);

        
        Map<String, Object> result = new Map<String, Object>();

        
        List<Fertilizer__c> fertilizers = [
            SELECT Id, Name FROM Fertilizer__c ORDER BY Name
        ];
        System.debug('✔ Fertilizers fetched: ' + fertilizers);
        result.put('fertilizers', fertilizers);

        List<Parameter__c> parameters = [
            SELECT Id, Name FROM Parameter__c ORDER BY Name
        ];
        System.debug('✔ Parameters fetched: ' + parameters);
        result.put('parameters', parameters);
        
        // Fetch the trial record 
        Trial__c trial = [
            SELECT Id, Start_Date__c, Crop__c 
            FROM Trial__c 
            WHERE Id = :trialId 
            LIMIT 1
        ];
        System.debug('✔ Trial fetched: ' + trial);

        result.put('crop', trial.Crop__c);

        
        if (trial.Start_Date__c == null) {
            System.debug('⚠ Trial has no Start_Date__c. Returning empty sets.');
            result.put('plotTreatments', new List<Plot_Treatment__c>());
            result.put('fertilizerApplications', new List<Plot_Fertilizer_Application__c>());
            result.put('parameterApplications', new List<Plot_Parameter_Application__c>());
            return result;
        }

        Date startDate = trial.Start_Date__c;
        System.debug('✔ Trial Start Date: ' + startDate);

        
        List<Trial_Usage__c> trialUsages = [
            SELECT Id, Record_Date__c 
            FROM Trial_Usage__c
            WHERE Trial__c = :trialId
        ];
        System.debug('✔ TrialUsages fetched: ' + trialUsages);


        List<Trial_Usage__c> trialUsages15 = new List<Trial_Usage__c>();
        List<Trial_Usage__c> trialUsages30 = new List<Trial_Usage__c>();
        List<Trial_Usage__c> trialUsages60 = new List<Trial_Usage__c>();
        List<Trial_Usage__c> trialUsages90 = new List<Trial_Usage__c>();
        List<Trial_Usage__c> trialUsages120 = new List<Trial_Usage__c>();
        List<Trial_Usage__c> trialUsages180 = new List<Trial_Usage__c>();
        List<Trial_Usage__c> trialUsages300 = new List<Trial_Usage__c>();

        
        for (Trial_Usage__c usage : trialUsages) {
            Integer daysDiff = startDate.daysBetween(usage.Record_Date__c);

            System.debug('➡ Usage: ' + usage.Id + 
                         ' | Record_Date=' + usage.Record_Date__c + 
                         ' | DaysDifference=' + daysDiff);

            
            if (daysDiff == 15) {
                System.debug(' Usage ' + usage.Id + ' included in 15-day bucket');
                trialUsages15.add(usage);
            } else if (daysDiff == 30) {
                System.debug(' Usage ' + usage.Id + ' included in 30-day bucket');
                trialUsages30.add(usage);
            } else if (daysDiff == 60) {
                System.debug(' Usage ' + usage.Id + ' included in 60-day bucket');
                trialUsages60.add(usage);
            } else if (daysDiff == 90) {
                System.debug(' Usage ' + usage.Id + ' included in 90-day bucket');
                trialUsages90.add(usage);
            } else if (daysDiff == 120) {
                System.debug(' Usage ' + usage.Id + ' included in 120-day bucket');
                trialUsages120.add(usage);
            }else if (daysDiff == 180) {
                System.debug(' Usage ' + usage.Id + ' included in 180-day bucket');
                trialUsages180.add(usage);
            }else if (daysDiff == 300) {
                System.debug(' Usage ' + usage.Id + ' included in 300-day bucket');
                trialUsages300.add(usage);
            }
            else {
                System.debug('⚠ Usage ' + usage.Id + ' ignored (outside days range )');
            }
        }

        
        Set<Id> trialUsageIds15 = new Set<Id>();
        Set<Id> trialUsageIds30 = new Set<Id>();
        Set<Id> trialUsageIds60 = new Set<Id>();
        Set<Id> trialUsageIds90 = new Set<Id>();
        Set<Id> trialUsageIds120 = new Set<Id>();
        Set<Id> trialUsageIds180 = new Set<Id>();
        Set<Id> trialUsageIds300 = new Set<Id>();

        for (Trial_Usage__c usage : trialUsages15) trialUsageIds15.add(usage.Id);
        for (Trial_Usage__c usage : trialUsages30) trialUsageIds30.add(usage.Id);
        for (Trial_Usage__c usage : trialUsages60) trialUsageIds60.add(usage.Id);
        for (Trial_Usage__c usage : trialUsages90) trialUsageIds90.add(usage.Id);
        for (Trial_Usage__c usage : trialUsages120) trialUsageIds120.add(usage.Id);
        for (Trial_Usage__c usage : trialUsages180) trialUsageIds180.add(usage.Id);
        for (Trial_Usage__c usage : trialUsages300) trialUsageIds300.add(usage.Id);

        System.debug('✔ trialUsageIds15=' + trialUsageIds15);
        System.debug('✔ trialUsageIds30=' + trialUsageIds30);
        System.debug('✔ trialUsageIds60=' + trialUsageIds60);
        System.debug('✔ trialUsageIds90=' + trialUsageIds90);
        System.debug('✔ trialUsageIds120=' + trialUsageIds120);
        System.debug('✔ trialUsageIds180=' + trialUsageIds180);
        System.debug('✔ trialUsageIds300=' + trialUsageIds300);

        
        List<Plot_Fertilizer_Application__c> fertilizerApps15 = fetchFertilizerApps(trialUsageIds15, '15');
        List<Plot_Parameter_Application__c> parameterApps15 = fetchParameterApps(trialUsageIds15, '15');

        List<Plot_Fertilizer_Application__c> fertilizerApps30 = fetchFertilizerApps(trialUsageIds30, '30');
        List<Plot_Parameter_Application__c> parameterApps30 = fetchParameterApps(trialUsageIds30, '30');

        List<Plot_Fertilizer_Application__c> fertilizerApps60 = fetchFertilizerApps(trialUsageIds60, '60');
        List<Plot_Parameter_Application__c> parameterApps60 = fetchParameterApps(trialUsageIds60, '60');

        List<Plot_Fertilizer_Application__c> fertilizerApps90 = fetchFertilizerApps(trialUsageIds90, '90');
        List<Plot_Parameter_Application__c> parameterApps90 = fetchParameterApps(trialUsageIds90, '90');
        
        List<Plot_Fertilizer_Application__c> fertilizerApps120 = fetchFertilizerApps(trialUsageIds120, '120');
        List<Plot_Parameter_Application__c> parameterApp120 = fetchParameterApps(trialUsageIds120, '120');

         List<Plot_Fertilizer_Application__c> fertilizerApps180 = fetchFertilizerApps(trialUsageIds180, '180');
        List<Plot_Parameter_Application__c> parameterApps180 = fetchParameterApps(trialUsageIds180, '180');

         List<Plot_Fertilizer_Application__c> fertilizerApps300 = fetchFertilizerApps(trialUsageIds300, '300');
        List<Plot_Parameter_Application__c> parameterApps300 = fetchParameterApps(trialUsageIds300, '300');

        // Fetch Plot Treatments
        List<Plot_Treatment__c> plotTreatments = [
            SELECT Id, Name
            FROM Plot_Treatment__c
            WHERE Type__c = 'Farmland'
            ORDER BY Name
        ];
        System.debug('✔ Plot Treatments fetched: ' + plotTreatments);

        
        result.put('plotTreatments', plotTreatments);

        // Set the application data for each time section (15, 30, 60, 90 days)
        result.put('fertilizerApplications15', fertilizerApps15);
        result.put('parameterApplications15', parameterApps15);

        result.put('fertilizerApplications30', fertilizerApps30);
        result.put('parameterApplications30', parameterApps30);

        result.put('fertilizerApplications60', fertilizerApps60);
        result.put('parameterApplications60', parameterApps60);

        result.put('fertilizerApplications90', fertilizerApps90);
        result.put('parameterApplications90', parameterApps90);

        result.put('fertilizerApplications120', fertilizerApps120);
        result.put('parameterApplications120', parameterApp120);

         result.put('fertilizerApplications180', fertilizerApps180);
        result.put('parameterApplications180', parameterApps180);

         result.put('fertilizerApplications300', fertilizerApps300);
        result.put('parameterApplications300', parameterApps300);

        System.debug('⬅ Returning final result=' + result);
        return result;
    }

    
    private static List<Plot_Fertilizer_Application__c> fetchFertilizerApps(Set<Id> trialUsageIds, String bucket) {
        System.debug('➡ fetchFertilizerApps for ' + bucket + '-day bucket | trialUsageIds=' + trialUsageIds);

        if (trialUsageIds.isEmpty()) {
            System.debug(' No Trial Usage Ids found for ' + bucket + '-day bucket.');
            return new List<Plot_Fertilizer_Application__c>();
        }

        List<Plot_Fertilizer_Application__c> apps = [
            SELECT Id, Plot_Treatment__c, Fertilizer__c, Application_Rate__c
            FROM Plot_Fertilizer_Application__c
            WHERE Trial_Usage__c IN :trialUsageIds
        ];
        System.debug(' Fertilizer Apps for ' + bucket + '-day bucket: ' + apps);
        return apps;
    }

    // Fetch Parameter Applications
    private static List<Plot_Parameter_Application__c> fetchParameterApps(Set<Id> trialUsageIds, String bucket) {
        System.debug('➡ fetchParameterApps for ' + bucket + '-day bucket | trialUsageIds=' + trialUsageIds);

        if (trialUsageIds.isEmpty()) {
            System.debug('No Trial Usage Ids found for ' + bucket + '-day bucket.');
            return new List<Plot_Parameter_Application__c>();
        }

        List<Plot_Parameter_Application__c> apps = [
            SELECT Id, Plot_Treatment__c, Parameter__c, Application_Rate__c
            FROM Plot_Parameter_Application__c
            WHERE Trial_Usage__c IN :trialUsageIds
        ];
        System.debug(' Parameter Apps for ' + bucket + '-day bucket: ' + apps);
        return apps;
    }
}