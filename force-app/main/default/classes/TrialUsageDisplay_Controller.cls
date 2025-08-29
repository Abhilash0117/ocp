public with sharing class TrialUsageDisplay_Controller {

    @AuraEnabled(cacheable=true)
    public static List<PlotTreatmentWrapper> getAllPlotTreatments(Id trialId) {
        List<PlotTreatmentWrapper> result = new List<PlotTreatmentWrapper>();

        System.debug('Apex: Received trialId = ' + trialId);

        try {
            List<Trial_Usage__c> trialUsages = [
                SELECT Id, Name, CreatedDate,Record_Date__c
                FROM Trial_Usage__c
                WHERE Trial__c = :trialId
                ORDER BY CreatedDate DESC
            ];

            System.debug('Apex: Retrieved ' + trialUsages.size() + ' Trial Usages.');

            Set<Id> usageIds = new Set<Id>();
            for (Trial_Usage__c usage : trialUsages) {
                usageIds.add(usage.Id);
            }

            Map<Id, List<Plot_Fertilizer_Application__c>> usageIdToFerts = new Map<Id, List<Plot_Fertilizer_Application__c>>();
            for (Plot_Fertilizer_Application__c fert : [
                SELECT Id, Name, Application_Rate__c,Plot_Treatment__r.Name,
                       Fertilizer__r.Name, Fertilizer__r.Type__c,
                       Application_UOM__c, MRP_UOM__c, MRP_Quantity__c,
                       Trial_Usage__c
                FROM Plot_Fertilizer_Application__c
                WHERE Trial_Usage__c IN :usageIds
            ]) {
                if (!usageIdToFerts.containsKey(fert.Trial_Usage__c)) {
                    usageIdToFerts.put(fert.Trial_Usage__c, new List<Plot_Fertilizer_Application__c>());
                }
                usageIdToFerts.get(fert.Trial_Usage__c).add(fert);
            }

            Map<Id, List<Plot_Parameter_Application__c>> usageIdToParams = new Map<Id, List<Plot_Parameter_Application__c>>();
            for (Plot_Parameter_Application__c param : [
                SELECT Id, Name, Application_Rate__c,Plot_Treatment__r.Name,
                       Parameter__r.Name,
                       Trial_Usage__c
                FROM Plot_Parameter_Application__c
                WHERE Trial_Usage__c IN :usageIds
            ]) {
                if (!usageIdToParams.containsKey(param.Trial_Usage__c)) {
                    usageIdToParams.put(param.Trial_Usage__c, new List<Plot_Parameter_Application__c>());
                }
                usageIdToParams.get(param.Trial_Usage__c).add(param);
            }

            for (Trial_Usage__c usage : trialUsages) {
                PlotTreatmentWrapper wrapper = new PlotTreatmentWrapper();
                wrapper.treatmentId = usage.Id;
                wrapper.treatmentName = usage.Name;
                wrapper.createdDate = usage.CreatedDate;
                wrapper.link = '/' + usage.Id;
                wrapper.recordDate = usage.Record_Date__c;
                wrapper.fertilizerApplications = usageIdToFerts.get(usage.Id) != null ? usageIdToFerts.get(usage.Id) : new List<Plot_Fertilizer_Application__c>();
                wrapper.parameterApplications = usageIdToParams.get(usage.Id) != null ? usageIdToParams.get(usage.Id) : new List<Plot_Parameter_Application__c>();
                wrapper.hasFertilizers = !wrapper.fertilizerApplications.isEmpty();
                wrapper.hasParameters = !wrapper.parameterApplications.isEmpty();
                result.add(wrapper);
            }

        } catch (Exception ex) {
            System.debug('Error in getAllPlotTreatments: ' + ex.getMessage());
        }

        return result;
    }

    public class PlotTreatmentWrapper {
        @AuraEnabled public Id treatmentId;
        @AuraEnabled public String treatmentName;
        @AuraEnabled public DateTime createdDate;
        @AuraEnabled public List<Plot_Fertilizer_Application__c> fertilizerApplications = new List<Plot_Fertilizer_Application__c>();
        @AuraEnabled public List<Plot_Parameter_Application__c> parameterApplications = new List<Plot_Parameter_Application__c>();
        @AuraEnabled public Boolean hasFertilizers;
        @AuraEnabled public Boolean hasParameters;
        @AuraEnabled public String link;
        @AuraEnabled public Date recordDate;
    }
}