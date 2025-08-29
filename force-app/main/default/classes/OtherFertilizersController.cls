public with sharing class OtherFertilizersController {
     @AuraEnabled(cacheable=true)
    public static Map<String, Id> getOtherFertilizerTags() {
        Map<String, Id> fertilizerMap = new Map<String, Id>();

        List<Fertilizer__c> fertilizers = [
            SELECT Id, Name
            FROM Fertilizer__c
            WHERE Name IN ('Other(Primary)', 'Other(Secondary)', 'Other(Biofertilizer)')
        ];

        for (Fertilizer__c fert : fertilizers) {
            if (fert.Name == 'Other(Primary)') {
                fertilizerMap.put('Primary Fertilizer', fert.Id);
            } else if (fert.Name == 'Other(Secondary)') {
                fertilizerMap.put('Secondary/Micronutrients', fert.Id);
            } else if (fert.Name == 'Other(Biofertilizer)') {
                fertilizerMap.put('Biofertilizer', fert.Id);
            }
        }

        return fertilizerMap;
    }

     @AuraEnabled
    public static void saveFertilizerUsages(List<FertilizerUsageWrapper> usageList) {
        List<Fertilizer_Usage__c> recordsToInsert = new List<Fertilizer_Usage__c>();

        for (FertilizerUsageWrapper usage : usageList) {
            if (String.isBlank(usage.fertilizerId)) {
                throw new AuraHandledException('Fertilizer ID is required for each usage entry.');
            }

            Fertilizer_Usage__c usageRecord = new Fertilizer_Usage__c();
            usageRecord.Fertilizer__c = usage.fertilizerId;
            usageRecord.Biofertilizer_use_Name_and_quantity__c = usage.fertilizerName;
            usageRecord.Consumption_Quantity__c = usage.consumptionQty;
            usageRecord.Consumption_UOM__c = usage.consumptionUOM;
            usageRecord.MRP_Quantity__c = usage.mrpQty;
            usageRecord.MRP_UOM__c = usage.mrpUOM;

           

            recordsToInsert.add(usageRecord);
        }

        if (!recordsToInsert.isEmpty()) {
            insert recordsToInsert;
        }
    }

      public class FertilizerUsageWrapper {
        @AuraEnabled public String fertilizerType;
        @AuraEnabled public String fertilizerName;
        @AuraEnabled public String consumptionQty;
        @AuraEnabled public String consumptionUOM;
        @AuraEnabled public String mrpQty;
        @AuraEnabled public String mrpUOM;
        @AuraEnabled public String fertilizerId;
       
    }

}