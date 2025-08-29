global with sharing class CustomTrialScreen_Controller {

@AuraEnabled(cacheable=true)
public static List<Farmlands__c> getAllFarmlands() {
    Map<String, String> codeToLabel = new Map<String, String>{
        'AP' => 'Andhra Pradesh',
        'KA' => 'Karnataka',
        'AN' => 'Andaman and Nicobar Islands',
        'AR' => 'Arunachal Pradesh',
        'AS' => 'Assam',
        'BR' => 'Bihar',
        'CH' => 'Chandigarh',
        'CT' => 'Chhattisgarh',
        'DL' => 'Delhi',
        'DD' => 'Daman and Diu',
        'DN' => 'Dadra and Nagar Haveli',
        'GA' => 'Goa',
        'GJ' => 'Gujarat',
        'HR' => 'Haryana',
        'HP' => 'Himachal Pradesh',
        'JK' => 'Jammu and Kashmir',
        'JH' => 'Jharkhand',
        'KL' => 'Kerala',
        'LD' => 'Lakshadweep',
        'MH' => 'Maharashtra',
        'MP' => 'Madhya Pradesh',
        'MN' => 'Manipur',
        'ML' => 'Meghalaya',
        'MZ' => 'Mizoram',
        'NL' => 'Nagaland',
        'OR' => 'Odisha',
        'PB' => 'Punjab',
        'PY' => 'Puducherry',
        'RJ' => 'Rajasthan',
        'SK' => 'Sikkim',
        'TN' => 'Tamil Nadu',
        'TG' => 'Telangana',
        'TR' => 'Tripura',
        'UP' => 'Uttar Pradesh',
        'WB' => 'West Bengal',
        'UT' => 'Uttarakhand'
    };

    Set<String> stateCodes = new Set<String>();

    try {
        User currentUser = [
            SELECT Profile.Name, State__c
            FROM User
            WHERE Id = :UserInfo.getUserId()
            LIMIT 1
        ];

        if (currentUser.Profile.Name == 'Agronomist' && !String.isBlank(currentUser.State__c)) {
            List<String> rawStates = currentUser.State__c.split(';');

            for (String stateEntry : rawStates) {
                String cleaned = stateEntry.trim();

                Boolean matched = false;

                for (String code : codeToLabel.keySet()) {
                    if (codeToLabel.get(code).equalsIgnoreCase(cleaned)) {
                        stateCodes.add(code);
                        matched = true;
                        break;
                    }
                }
                if (!matched && codeToLabel.containsKey(cleaned.toUpperCase())) {
                    stateCodes.add(cleaned.toUpperCase());
                    matched = true;
                }

                if (!matched) {
                    System.debug('⚠️ Unrecognized state label: "' + cleaned + '"');
                }
            }
            System.debug('✅ Resolved state codes: ' + stateCodes);
        }
    } catch (Exception ex) {
        System.debug('Error retrieving user states: ' + ex.getMessage());
    }
    String baseQuery = 'SELECT Id, Name, Farmer__c, Farmer__r.Name, Address__c, ' +
                       'Address__Street__s, Address__City__s, Address__PostalCode__s, ' +
                       'Address__StateCode__s, Address__CountryCode__s FROM Farmlands__c';

    if (!stateCodes.isEmpty()) {
        return Database.query(baseQuery + ' WHERE Address__StateCode__s IN :stateCodes LIMIT 100');
    } else {
        return Database.query(baseQuery + ' LIMIT 100');
    }
}
    @AuraEnabled
    public static String saveTrialWithMembers(Trial__c trialRecord, List<Id> farmlandIds) {
        if (trialRecord == null) {
            throw new AuraHandledException('Missing trial data.');
        }
        insert trialRecord;
        if (farmlandIds != null && !farmlandIds.isEmpty()) {
            List<Trial_Member__c> trialMembers = new List<Trial_Member__c>();
            for (Id farmlandId : farmlandIds) {
                trialMembers.add(new Trial_Member__c(
                    Trial__c = trialRecord.Id,
                    Farmland__c = farmlandId
                ));
            }
            insert trialMembers;
        }
        return trialRecord.Id;
    }
}