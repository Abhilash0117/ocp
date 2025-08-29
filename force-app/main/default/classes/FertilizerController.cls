public with sharing class FertilizerController {
@AuraEnabled(cacheable=true)
public static Map<String, Id> getOtherFertilizerIds() {
    Map<String, Id> result = new Map<String, Id>();
    List<Fertilizer__c> others = [
        SELECT Id, Name, Type__c
        FROM Fertilizer__c
        WHERE Name IN ('Other(Primary)', 'Other(Secondary)', 'Other(Biofertilizer)')
    ];
    for (Fertilizer__c f : others) {
        result.put(f.Name, f.Id);
    }
    return result;
}

@AuraEnabled(cacheable=true)
public static List<FertilizerUsageWrapper> getFertilizersWithUsage(String recordId, String objectType, String selectedSeason, String selectedCrop) {
    System.debug('recordId-->' + recordId);
    System.debug('objectType-->' + objectType);
    System.debug('selectedSeason-->' + selectedSeason);
    System.debug('selectedCrop-->' + selectedCrop);

    List<Fertilizer__c> allFertilizers = [
       SELECT Id, Name, Type__c
        FROM Fertilizer__c
        WHERE Name NOT IN ('Other(Primary)', 'Other(Secondary)')
        ORDER BY Type__c, Name
    ];

    List<FertilizerUsageWrapper> result = new List<FertilizerUsageWrapper>();
    if (String.isBlank(recordId) || String.isBlank(objectType)) {
        for (Fertilizer__c fert : allFertilizers) {
            result.add(new FertilizerUsageWrapper(fert, null));
        }
        return result;
    }

    Id contextId = recordId;
    Map<Id, Fertilizer_Usage__c> fertIdToUsage = new Map<Id, Fertilizer_Usage__c>();

    if (!String.isBlank(selectedSeason) && !String.isBlank(selectedCrop)) {
        List<Fertilizer_Usage__c> usages = [
            SELECT Id, Fertilizer__c, Consumption_Quantity__c, Consumption_UOM__c,
                MRP_Quantity__c, MRP_UOM__c, Dealer_Margin_Quantity__c,
                Margin_UOM__c, Annual_Traded_Vol_Kg_Quantity__c, Current_Stock__c,
                Current_Stock_UOM__c, Feedback__c, Farmland__c, Season__c, Crop_Grown__c,Annual_Traded_UOM__c
            FROM Fertilizer_Usage__c
            WHERE (Farmland__c = :contextId OR Account__c = :contextId )
            AND Season__c = :selectedSeason
            AND Crop_Grown__c = :selectedCrop
        ];
        for (Fertilizer_Usage__c usage : usages) {
            fertIdToUsage.put(usage.Fertilizer__c, usage);
        }
    }

    for (Fertilizer__c fert : allFertilizers) {
        Fertilizer_Usage__c usage = fertIdToUsage.get(fert.Id);
        result.add(new FertilizerUsageWrapper(fert, usage));
    }

    return result;
}

@AuraEnabled(cacheable=true)
public static Map<String, String> getFarmlandCropInfo(Id farmlandId) { 
    Farmer__c farm = [
        SELECT Id, Name, Crop_Grown_During_Rabi1__c, Crop_Grown_During_Kharif1__c
        FROM Farmer__c
        WHERE Id = :farmlandId
        LIMIT 1
    ];

    return new Map<String, String>{
        'rabiCrop' => farm.Crop_Grown_During_Rabi1__c,
        'kharifCrop' => farm.Crop_Grown_During_Kharif1__c
    };
}

@AuraEnabled(cacheable=true)
public static List<String> getFertilizerTypePicklistValues() {
    List<String> picklistValues = new List<String>();
    Schema.DescribeFieldResult fieldResult = Fertilizer__c.Type__c.getDescribe();
    List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
    for(Schema.PicklistEntry entry : ple) {
        picklistValues.add(entry.getLabel());
    }
    return picklistValues;
}



@AuraEnabled
public static void saveFertilizerUsages(List<Fertilizer_Usage__c> usages, String recordId, String objectType, String selectedCrop, String selectedSeason) {
    System.debug('Starting saveFertilizerUsages');
    
    try {
        if (String.isBlank(recordId)) {
            //throw new AuraHandledException('Missing recordId parameter');
        }
        if (String.isBlank(objectType)) {
            //throw new AuraHandledException('Missing objectType parameter');
        }

        Id farmerId;
        if (objectType == 'Account') {
            farmerId = recordId;
        } else if (objectType == 'Farmer__c') {
            Farmer__c land = [SELECT Id,Name FROM Farmer__c WHERE Id = :recordId LIMIT 1];
            farmerId = land.Id;
        } else {
            throw new AuraHandledException('Unsupported object type: ' + objectType);
        }

        // Collect fertilizer-season pairs
        Set<String> fertilizerSeasonKeys = new Set<String>();
        for (Fertilizer_Usage__c usage : usages) {
            if (usage?.Fertilizer__c != null && selectedSeason != null) {
                fertilizerSeasonKeys.add(usage.Fertilizer__c + '-' + selectedSeason);
            }
        }

        List<Fertilizer_Usage__c> existingUsages = new List<Fertilizer_Usage__c>();
        if (!fertilizerSeasonKeys.isEmpty()) {
            if (objectType == 'Account') {
                existingUsages = [
                    SELECT Id, Fertilizer__c, Season__c
                    FROM Fertilizer_Usage__c 
                    WHERE Account__c = :farmerId
                    AND Season__c = :selectedSeason
                ];
            } else {
                existingUsages = [
                    SELECT Id, Fertilizer__c, Season__c
                    FROM Fertilizer_Usage__c 
                    WHERE Farmer__c = :recordId
                    AND Season__c = :selectedSeason
                ];
            }
        }

        Map<String, Fertilizer_Usage__c> fertilizerSeasonToUsage = new Map<String, Fertilizer_Usage__c>();
        for (Fertilizer_Usage__c usage : existingUsages) {
            String key = usage.Fertilizer__c + '-' + usage.Season__c;
            fertilizerSeasonToUsage.put(key, usage);
        }

        List<Fertilizer_Usage__c> usagesToUpsert = new List<Fertilizer_Usage__c>();
        for (Fertilizer_Usage__c inputUsage : usages) {
            if (inputUsage == null || inputUsage.Fertilizer__c == null) continue;

            String key = inputUsage.Fertilizer__c + '-' + selectedSeason;
            Fertilizer_Usage__c targetUsage;

            if (fertilizerSeasonToUsage.containsKey(key)) {
                // this is for updating fertilizer Usages
                targetUsage = fertilizerSeasonToUsage.get(key);
                targetUsage.Consumption_Quantity__c = inputUsage.Consumption_Quantity__c;
                targetUsage.Biofertilizer_use_Name_and_quantity__c = inputUsage.Biofertilizer_use_Name_and_quantity__c;
                targetUsage.Consumption_UOM__c = inputUsage.Consumption_UOM__c;
                targetUsage.MRP_Quantity__c = inputUsage.MRP_Quantity__c;
                targetUsage.MRP_UOM__c = inputUsage.MRP_UOM__c;
                targetUsage.Dealer_Margin_Quantity__c = inputUsage.Dealer_Margin_Quantity__c;
                targetUsage.Margin_UOM__c = inputUsage.Margin_UOM__c;
                targetUsage.Annual_Traded_Vol_Kg_Quantity__c = inputUsage.Annual_Traded_Vol_Kg_Quantity__c;
                targetUsage.Current_Stock__c = inputUsage.Current_Stock__c;
                targetUsage.Current_Stock_UOM__c = inputUsage.Current_Stock_UOM__c;
                targetUsage.Feedback__c = inputUsage.Feedback__c;
                targetUsage.Crop_Grown__c = selectedCrop;
                targetUsage.Annual_Traded_UOM__c = inputUsage.Annual_Traded_UOM__c;
            } else {
                // this is for inserting fertilizer usages
                targetUsage = new Fertilizer_Usage__c();
                targetUsage.Fertilizer__c = inputUsage.Fertilizer__c;
                targetUsage.Biofertilizer_use_Name_and_quantity__c = inputUsage.Biofertilizer_use_Name_and_quantity__c;
                targetUsage.Consumption_Quantity__c = inputUsage.Consumption_Quantity__c;
                targetUsage.Consumption_UOM__c = inputUsage.Consumption_UOM__c;
                targetUsage.MRP_Quantity__c = inputUsage.MRP_Quantity__c;
                targetUsage.MRP_UOM__c = inputUsage.MRP_UOM__c;
                targetUsage.Dealer_Margin_Quantity__c = inputUsage.Dealer_Margin_Quantity__c;
                targetUsage.Margin_UOM__c = inputUsage.Margin_UOM__c;
                targetUsage.Annual_Traded_Vol_Kg_Quantity__c = inputUsage.Annual_Traded_Vol_Kg_Quantity__c;
                targetUsage.Current_Stock__c = inputUsage.Current_Stock__c;
                targetUsage.Current_Stock_UOM__c = inputUsage.Current_Stock_UOM__c;
                targetUsage.Feedback__c = inputUsage.Feedback__c;
                targetUsage.Crop_Grown__c = selectedCrop;
                targetUsage.Season__c = selectedSeason;
                targetUsage.Annual_Traded_UOM__c = inputUsage.Annual_Traded_UOM__c;

                if (objectType == 'Account') {
                    targetUsage.Account__c = farmerId;
                } else {
                    //targetUsage.Farmland__c = recordId;
                    targetUsage.Farmer__c = recordId;
                }
            }

            usagesToUpsert.add(targetUsage);
        }

        if (!usagesToUpsert.isEmpty()) {
            upsert usagesToUpsert;
        }
    } catch (Exception e) {
        System.debug('ERROR: ' + e.getMessage());
        //throw new AuraHandledException('Error saving fertilizer usage: ' + e.getMessage());
    }
    System.debug('Completed saveFertilizerUsages');
}

public class FertilizerUsageWrapper {
    @AuraEnabled public Fertilizer__c fertilizer;
    @AuraEnabled public Fertilizer_Usage__c usage;
    
    public FertilizerUsageWrapper(Fertilizer__c fert, Fertilizer_Usage__c use) {
        fertilizer = fert;
        usage = use;
    }
}
}