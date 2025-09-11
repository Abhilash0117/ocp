public with sharing class TrialMatrixTableController {

    @AuraEnabled(cacheable=true)
    public static Map<String, Object> getMatrixData(Id trialId) {
        Map<String, Object> result = new Map<String, Object>();

        try {
            List<Fertilizer__c> fertilizers = [SELECT Id, Name FROM Fertilizer__c ORDER BY Name];
            result.put('fertilizers', fertilizers);

            List<Parameter__c> parameters = [SELECT Id, Name FROM Parameter__c ORDER BY Name];
            result.put('parameters', parameters);

            Trial__c trial = [SELECT Id, Start_Date__c, Crop__c, Type__c FROM Trial__c WHERE Id = :trialId LIMIT 1];
            result.put('crop', trial.Crop__c);

            if (trial.Start_Date__c == null) {
                result.put('plotTreatments', new List<Plot_Treatment__c>());
                return result;
            }

            Date startDate = trial.Start_Date__c;

            String plotType;
            if (trial.Type__c == 'KVK' || trial.Type__c == 'Farmland Demo') {
                plotType = 'Farmland';
            } else if (trial.Type__c == 'Government' || trial.Type__c == 'Partner Companies') {
                plotType = 'Government';
            }

            List<Plot_Treatment__c> plotTreatments = [
                SELECT Id, Name, Type__c
                FROM Plot_Treatment__c
                WHERE Type__c = :plotType
                ORDER BY Name
            ];
            result.put('plotTreatments', plotTreatments);

            List<Trial_Usage__c> trialUsages = [
                SELECT Id, Record_Date__c 
                FROM Trial_Usage__c
                WHERE Trial__c = :trialId
            ];

            // Segregating trial usages into Buckets based on day ranges
            Map<Integer, List<Trial_Usage__c>> buckets = new Map<Integer, List<Trial_Usage__c>>{
                15 => new List<Trial_Usage__c>(),
                30 => new List<Trial_Usage__c>(),
                60 => new List<Trial_Usage__c>(),
                90 => new List<Trial_Usage__c>(),
                120 => new List<Trial_Usage__c>(),
                180 => new List<Trial_Usage__c>(),
                300 => new List<Trial_Usage__c>()
            };

            for (Trial_Usage__c usage : trialUsages) {
                Integer diff = startDate.daysBetween(usage.Record_Date__c);
                if (buckets.containsKey(diff)) {
                    buckets.get(diff).add(usage);
                }
            }

            Map<Integer, List<Plot_Fertilizer_Application__c>> fertAppsMap = new Map<Integer, List<Plot_Fertilizer_Application__c>>();
            Map<Integer, List<Plot_Parameter_Application__c>> paramAppsMap = new Map<Integer, List<Plot_Parameter_Application__c>>();

            for (Integer key : buckets.keySet()) {
                Set<Id> usageIds = new Set<Id>();
                for (Trial_Usage__c u : buckets.get(key)) {
                    usageIds.add(u.Id);
                }

                fertAppsMap.put(key, fetchFertilizerApps(usageIds));
                paramAppsMap.put(key, fetchParameterApps(usageIds));
            }

            // Adding application rates to result map
            for (Integer d : new List<Integer>{15,30,60,90,120,180,300}) {
                result.put('fertilizerApplications' + d, fertAppsMap.get(d));
                result.put('parameterApplications' + d, paramAppsMap.get(d));
            }

        } catch (QueryException qEx) {
            System.debug('QueryException in getMatrixData: ' + qEx.getMessage());
        } catch (Exception ex) {
            System.debug('Exception in getMatrixData: ' + ex.getMessage());
        }

        return result;
    }

    private static List<Plot_Fertilizer_Application__c> fetchFertilizerApps(Set<Id> trialUsageIds) {
        if (trialUsageIds.isEmpty()) return new List<Plot_Fertilizer_Application__c>();
        try {
            return [
                SELECT Id, Plot_Treatment__c, Fertilizer__c, Application_Rate__c
                FROM Plot_Fertilizer_Application__c
                WHERE Trial_Usage__c IN :trialUsageIds
            ];
        } catch (Exception ex) {
            System.debug('Error fetching Fertilizer Applications: ' + ex.getMessage());
            return new List<Plot_Fertilizer_Application__c>();
        }
    }

    private static List<Plot_Parameter_Application__c> fetchParameterApps(Set<Id> trialUsageIds) {
        if (trialUsageIds.isEmpty()) return new List<Plot_Parameter_Application__c>();
        try {
            return [
                SELECT Id, Plot_Treatment__c, Parameter__c, Application_Rate__c
                FROM Plot_Parameter_Application__c
                WHERE Trial_Usage__c IN :trialUsageIds
            ];
        } catch (Exception ex) {
            System.debug('Error fetching Parameter Applications: ' + ex.getMessage());
            return new List<Plot_Parameter_Application__c>();
        }
    }
}