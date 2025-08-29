public with sharing class LeadCreationTable_Controller {
    
@AuraEnabled
public static List<Id> createFarmerRecords(List<Map<String, String>> farmers, Id visitId) {
    System.debug('createFarmerRecords called');
    List<Farmer__c> farmerList = new List<Farmer__c>();
    List<Farmlands__c> farmlandList = new List<Farmlands__c>();
    List<Id> createdFarmerIds = new List<Id>();

    if (farmers == null || farmers.isEmpty()) {
        throw new AuraHandledException('Input list is empty.');
    }

    try {
        System.debug(' executing  88 th line');
        for (Map<String, String> row : farmers) {
            if (row == null || String.isBlank(row.get('name')) || String.isBlank(row.get('mobile')) || 
                String.isBlank(row.get('street')) || 
                String.isBlank(row.get('city')) || String.isBlank(row.get('state')) || 
                String.isBlank(row.get('postalCode')) || String.isBlank(row.get('villageDistrict')) ||
                String.isBlank(row.get('landSizeArea')) || String.isBlank(row.get('landSizeUOM'))) {
                    System.debug(row.get('name'));
                     System.debug(row.get('mobile'));
                     System.debug(row.get('email'));
                     System.debug(row.get('street'));
                     System.debug(row.get('city'));
                     System.debug(row.get('state'));
                     System.debug(row.get('postalCode'));
                     System.debug(row.get('villageDistrict'));
                     System.debug(row.get('landSizeArea'));
                     System.debug(row.get('landSizeUOM'));
                throw new AuraHandledException('All fields are required including land and address.');
            }

        }
         System.debug(' executing  98 th line');
         

        for (Map<String, String> row : farmers) {
            Farmer__c farmer = new Farmer__c(
                Name = row.get('name'),
                Email__c = row.get('email'),
                Mobile_Number__c = row.get('mobile'),
                Visit__c = visitId,
                Address__Street__s = row.get('street'),
                City__c = row.get('city'),
                Address__StateCode__s = row.get('state'),
                Address__PostalCode__s = row.get('postalCode'),
                Address__CountryCode__s = row.get('countryCode'),
                District__c = row.get('villageDistrict'),
                Consent_for_Capturing_Data__c = row.get('consent'),
                Consent_for_Sending_Messages__c = row.get('consentMessage')
            );
            farmerList.add(farmer);
        }

        System.System.debug('127th line executing............');

        insert farmerList;
        System.debug(' executing  117 th line');
        Visit__c visitGeolocation = [
            SELECT Id, Punch_In_GeoLocation__Latitude__s, Punch_In_GeoLocation__Longitude__s 
            FROM Visit__c 
            WHERE Id = :visitId 
            LIMIT 1
        ];

        // for (Integer i = 0; i < farmerList.size(); i++) {
        //     Farmer__c farmer = farmerList[i];
        //     Map<String, String> row = farmers[i];

        //     Farmlands__c farmland = new Farmlands__c(
        //         Farmer__c = farmer.Id,
        //         Address__Street__s = row.get('street'),
        //         City__c = row.get('city'),
        //         Address__StateCode__s = row.get('state'),
        //         Address__PostalCode__s = row.get('postalCode'),
        //         Address__CountryCode__s = row.get('countryCode'),
        //         District__c = row.get('villageDistrict'),
        //         Land_Size_Area_acre_ha__c = Decimal.valueOf(row.get('landSizeArea')),
        //         Land_Size_UOM__c = row.get('landSizeUOM'),
        //         GeoLocation__Latitude__s = visitGeolocation.Punch_In_GeoLocation__Latitude__s,
        //         GeoLocation__Longitude__s = visitGeolocation.Punch_In_GeoLocation__Longitude__s
        //     );
        //     farmlandList.add(farmland);
        // }

       // insert farmlandList;

        for (Farmer__c farmer : farmerList) {
            createdFarmerIds.add(farmer.Id);
        }

    } catch (DmlException e) {
        
        if (e.getDmlType(0) == StatusCode.DUPLICATES_DETECTED) {
            throw new AuraHandledException('A farmer with this mobile number already exists.');
        }
        throw new AuraHandledException('Error creating farmer records: ' + e.getMessage());
    } catch (Exception e) {
        throw new AuraHandledException('Unexpected error: ' + e.getMessage());
    }

    return createdFarmerIds;
}



    @AuraEnabled(cacheable=true)
    public static List<Map<String, String>> getIndianStates() {
        List<Map<String, String>> stateValues = new List<Map<String, String>>();
        try {
            Schema.DescribeFieldResult fieldResult = User.State__c.getDescribe();
            for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
                stateValues.add(new Map<String, String>{
                    'label' => entry.getLabel(),
                    'value' => entry.getValue()
                });
            }
        } catch (Exception e) {
           // throw new AuraHandledException('Error retrieving state values: ' + e.getMessage());
        }
        return stateValues;
    }
    @AuraEnabled
    public static void updateFarmerStages(List<Id> farmerIds) {
    List<Farmer__c> farmersToUpdate = [
        SELECT Id FROM Farmer__c WHERE Id IN :farmerIds
    ];

    for (Farmer__c farmer : farmersToUpdate) {
        farmer.Farmer_Stage__c = 'Demo Showcased'; 
    }

    update farmersToUpdate;
}
@AuraEnabled(cacheable=true)
public static List<Map<String, String>> getCityPicklistOptions() {
    List<Map<String, String>> options = new List<Map<String, String>>();
    try {
        Schema.DescribeFieldResult fieldResult = Farmlands__c.City__c.getDescribe();
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
            options.add(new Map<String, String>{
                'label' => entry.getLabel(),
                'value' => entry.getValue()
            });
        }
    } catch (Exception e) {
        throw new AuraHandledException('Error retrieving city values: ' + e.getMessage());
    }
    return options;
}

@AuraEnabled(cacheable=true)
public static List<Map<String, String>> getVillageDistrictOptionsForFarmer() {
    List<Map<String, String>> options = new List<Map<String, String>>();
    Schema.DescribeFieldResult fieldResult = Farmer__c.District__c.getDescribe();
    for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
        options.add(new Map<String, String>{
            'label' => entry.getLabel(),
            'value' => entry.getValue()
        });
    }
    return options;
}

@AuraEnabled(cacheable=true)
public static List<Map<String, String>> getDistrictOptionsForFarmland() {
    List<Map<String, String>> options = new List<Map<String, String>>();
    Schema.DescribeFieldResult fieldResult = Farmlands__c.District__c.getDescribe();
    for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
        options.add(new Map<String, String>{
            'label' => entry.getLabel(),
            'value' => entry.getValue()
        });
    }
    return options;
}



}