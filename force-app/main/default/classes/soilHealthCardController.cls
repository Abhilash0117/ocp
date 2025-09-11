public with sharing class soilHealthCardController {
    @AuraEnabled
    public static List<Trial_Member__c> getTrialMembers(Id trialId) {
        System.debug('trialId========:====>'+trialId);
        return [
            SELECT Id, Name,Farmland__r.Name,
                   Farmland__r.Address__c,
                   Farmland__r.Farmer__r.Name,
                   (SELECT Id,MOP_1__c,SSP__c,MOP_2__c,MOP_3__c,TSP__c,Urea_1__c,Available_Manganese_mg_kg__c,Organic_Carbon_SOC__c,Available_Sulphur_mg_kg__c,
                    Urea_2__c,Available_Iron_mg_kg__c,Electrical_Conductivity__c,PH__c,Available_Zinc_mg_kg__c,Urea_3__c,Organic_Matter__c,Soil_Health_Index__c,Soil_Depth__c,DAP__c,
                    Available_Copper_mg_kg__c,Carbon_Stock_T_Ha__c,Available_Boron_mg_kg__c,Availble_Phosphorous_P__c,Available_Potassium_K__c,Available_Nitrogen_N__c 
                    FROM Soil_Health_Cards__r)
            FROM Trial_Member__c
            WHERE Trial__c = :trialId
        ];
    }
    @AuraEnabled
    public static void saveSoilHealthCards(List<Soil_Health_Card__c> cards) {
        insert cards;
    }
    @AuraEnabled
    public static void updateSoilHealthCards(List<Soil_Health_Card__c> soilCards){
        System.debug('soilCards===>>'+soilCards);
        if (soilCards == null || soilCards.isEmpty()) {
            throw new AuraHandledException('No records to save.');
        }
        try {
            upsert soilCards;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}