/**
 * Class Name     : SoilHealthCardDetailsCompController
 * Author         : Umesh Dadhaniya
 * Created Date   : 20/06/2025
 * Purpose        : 
 *   - Retrieves and processes Soil_Health_Card__c records for rendering soil health indicators.
 *   - Dynamically evaluates field values based on custom metadata (Soil_Health_Card_Condition__mdt).
 *   - Maps each condition to its respective severity level: Red, Yellow, Green, Orange, or Gray.
 *   - Used by LWC component for displaying soil health cards with emojis and color indicators.
 *
 * Notes:
 *   - Uses dynamic SOQL query based on available metadata fields.
 *   - Matches custom metadata MasterLabel against field labels to support dynamic UI binding.
 *   - Handles normalization of range inputs and evaluates numeric conditions safely.
 *   - Supports display logic even if the record has missing or incomplete field data.
 *   - Custom object: Soil_Health_Card__c
 *   - Custom Metadata: Soil_Health_Card_Condition__mdt
 */
public with sharing class SoilHealthCardDetailsCompController {
    
    public class FieldConditionResult {
        @AuraEnabled public String fieldName { get; set; }
        @AuraEnabled public String conditionLevel { get; set; }
        @AuraEnabled public Decimal value { get; set; }
        @AuraEnabled public String label { get; set; }
        @AuraEnabled public String matchedKeyword { get; set; }
        @AuraEnabled public String matchedRange { get; set; }
    }

    public class CardWrapper {
        @AuraEnabled public Soil_Health_Card__c card { get; set; }
        @AuraEnabled public List<FieldConditionResult> conditions { get; set; }
        @AuraEnabled public String ownerName { get; set; }
        @AuraEnabled public String createdDate { get; set; }
    }

     // Added By Indu
    private static Boolean evaluateCondition(Decimal value, String condition) {
        if (String.isBlank(condition)) return false;
        condition = condition.trim().replace('–', '-').replace('—', '-'); // normalize dash

        // Handle OR conditions like "5.5 - 6.4 or 7.6 - 8.4"
        List<String> orParts = condition.split('(?i)or');
        for (String part : orParts) {
            part = part.trim();

            // Handle ranges: "10 - 30"
            if (part.indexOf('-') > -1 && !part.startsWith('-')) {
                List<String> bounds = part.split('-');
                if (bounds.size() == 2) {
                    Decimal lower = Decimal.valueOf(bounds[0].trim());
                    Decimal upper = Decimal.valueOf(bounds[1].trim());
                    if (value >= lower && value <= upper) {
                        return true;
                    }
                }
            }
            // Handle >=
            else if (part.startsWith('>=')) {
                Decimal threshold = Decimal.valueOf(part.substring(2).trim());
                if (value >= threshold) return true;
            }
            // Handle <=
            else if (part.startsWith('<=')) {
                Decimal threshold = Decimal.valueOf(part.substring(2).trim());
                if (value <= threshold) return true;
            }
            // Handle >
            else if (part.startsWith('>')) {
                Decimal threshold = Decimal.valueOf(part.substring(1).trim());
                if (value > threshold) return true;
            }
            // Handle <
            else if (part.startsWith('<')) {
                Decimal threshold = Decimal.valueOf(part.substring(1).trim());
                if (value < threshold) return true;
            }
            // Handle exact equality case
            else {
                try {
                    Decimal threshold = Decimal.valueOf(part);
                    if (value == threshold) return true;
                } catch (Exception e) {
                    System.debug('Skipping invalid condition part: ' + part);
                }
            }
        }
        return false;
    }

    /*private static Decimal safeDecimal(String input) {
        try {
            return Decimal.valueOf(input.replace('>=', '').replace('<', '').replace('>', '').replace(',', '').trim());
        } catch (Exception e) {
            System.debug('Failed to parse decimal: ' + input);
            return null;
        }
    }*/
    
    

    private static String matchKeyword(String label, List<String> fieldLabels) {
        for (String keyword : fieldLabels) {
            if (label != null && label.toLowerCase().contains(keyword.toLowerCase())) {
                return keyword;
            }
        }
        return '';
    }

    @AuraEnabled
    public static CardWrapper getCardDetails(Id recordId) {
        system.debug('recordId-->'+recordId);
        try {
            List<Soil_Health_Card_Condition__mdt> conditionList = [
                SELECT DeveloperName, MasterLabel,
                       Red_Low_Deficient__c,
                       Yellow_Medium_Moderate__c,
                       Green_High_Sufficient__c,
                       Orange_Low__c
                FROM Soil_Health_Card_Condition__mdt
                ORDER BY MasterLabel
            ];

            Map<String, Schema.SObjectField> fieldDescribeMap = Schema.SObjectType.Soil_Health_Card__c.fields.getMap();
            Map<String, String> fieldLabelsMap = new Map<String, String>();
            for (String fieldName : fieldDescribeMap.keySet()) {
                fieldLabelsMap.put(fieldName, fieldDescribeMap.get(fieldName).getDescribe().getLabel());
            }

            Set<String> validFieldNames = new Set<String>();
            for (Soil_Health_Card_Condition__mdt cond : conditionList) {
                String apiField = cond.DeveloperName + '__c';
                if (fieldDescribeMap.containsKey(apiField)) {
                    validFieldNames.add(apiField);
                } else {
                    System.debug('Skipping invalid field: ' + apiField);
                }
            }

            /*String baseQuery =
                'SELECT Id, CreatedDate, Owner.Name, Address__c, Address__Street__s, Address__City__s, Address__StateCode__s, ' +
                'Address__CountryCode__s, Address__PostalCode__s, ' +
                'Soil_Sample__r.Sample_Collected_Date__c, Available_Nitrogen_N__c, ' +
                'Farmer_Name__r.Name, Farmer_Name__r.Mobile_Number__c, ' +
                'Farmer_Name__r.Address__Street__s, Farmer_Name__r.Address__City__s, ' +
                'Farmer_Name__r.Address__StateCode__s, Farmer_Name__r.Address__CountryCode__s, ' +
                'Farmer_Name__r.Address__PostalCode__s, Soil_Sample__r.Land_Size_Area_acre_ha__c, Soil_Type__c';*/
            String baseQuery =
                'SELECT Id, CreatedDate, Owner.Name, Address__c, Address__Street__s, Address__City__s, Address__StateCode__s, ' +
                'Address__CountryCode__s, Address__PostalCode__s, ' +
                'Soil_Sample__r.Sample_Collection_Date_Time__c,  ' +
                'Soil_Sample__r.Farmer__r.Name, Soil_Sample__r.Farmer__r.Mobile_Number__c, ' +
                'Soil_Sample__r.Farmer__r.Address__Street__s, Soil_Sample__r.Farmer__r.Address__City__s, ' +
                'Soil_Sample__r.Farmer__r.Address__StateCode__s, Soil_Sample__r.Farmer__r.Address__CountryCode__s, ' +
                'Soil_Sample__r.Farmer__r.Address__PostalCode__s, Soil_Sample__r.Land_Size_Area_acre_ha__c, Soil_Sample__r.Soil_Type__c,Soil_Sample__r.Crop__c,Soil_Sample__r.Farmer__r.Survey_No__c, ' +
                'DAP__c, MOP_1__c, Urea_1__c, ' +  
                'SSP__c, MOP_2__c, Urea_2__c, ' +  
                'TSP__c, MOP_3__c, Urea_3__c, Soil_Sample__r.Test_Centre_Address__c, ' +
                'Soil_Sample__r.Farmer__r.Plot_Address__Street__s, Soil_Sample__r.Farmer__r.Plot_Address__City__s, ' +
                'Soil_Sample__r.Farmer__r.Plot_Address__StateCode__s, Soil_Sample__r.Farmer__r.Plot_Address__CountryCode__s, ' +
                'Soil_Sample__r.Farmer__r.Plot_Address__PostalCode__s ' ;


            for (String f : validFieldNames) {
                baseQuery += ', ' + f;
            }
            baseQuery += ' FROM Soil_Health_Card__c WHERE Id = :recordId OR Soil_Sample__c =:recordId LIMIT 1';

            Soil_Health_Card__c record = (Soil_Health_Card__c) Database.query(baseQuery);
            List<FieldConditionResult> results = new List<FieldConditionResult>();

            for (Soil_Health_Card_Condition__mdt cond : conditionList) {
                String fieldApi = cond.DeveloperName + '__c';
                Decimal value = 0;
                String level = 'gray';
                String matchedRange = '';
                Boolean hasAnyCondition = false;
                Object rawVal = validFieldNames.contains(fieldApi) ? record.get(fieldApi) : null;

                /*if (rawVal != null) {
                    try {
                        value = (Decimal) rawVal;
                    } catch (Exception e) {
                        System.debug('Invalid decimal for ' + fieldApi);
                        continue;
                    }

                    if (!String.isBlank(cond.Red_Low_Deficient__c)) {
                        hasAnyCondition = true;
                        Decimal threshold = safeDecimal(cond.Red_Low_Deficient__c);
                        if (threshold != null && value < threshold) {
                            level = 'red';
                            matchedRange = cond.Red_Low_Deficient__c;
                        }
                    }

                    if (level == 'gray' && !String.isBlank(cond.Yellow_Medium_Moderate__c)) {
                        hasAnyCondition = true;
                        String normalized = cond.Yellow_Medium_Moderate__c.replace('–', '-').replace('—', '-');
                        if (normalized.contains('-')) {
                            String[] range = normalized.split('-');
                            if (range.size() == 2) {
                                Decimal lower = safeDecimal(range[0]);
                                Decimal upper = safeDecimal(range[1]);
                                if (lower != null && upper != null && value >= lower && value <= upper) {
                                    level = 'yellow';
                                    matchedRange = cond.Yellow_Medium_Moderate__c;
                                }
                            }
                        }
                    }

                    if (level == 'gray' && !String.isBlank(cond.Green_High_Sufficient__c)) {
                        hasAnyCondition = true;
                        Decimal threshold = safeDecimal(cond.Green_High_Sufficient__c);
                        if (threshold != null && value > threshold) {
                            level = 'green';
                            matchedRange = cond.Green_High_Sufficient__c;
                        }
                    }

                    if (level == 'gray' && !String.isBlank(cond.Orange_Low__c)) {
                        hasAnyCondition = true;
                        Decimal threshold = safeDecimal(cond.Orange_Low__c);
                        if (threshold != null && value >= threshold) {
                            level = 'orange';
                            matchedRange = cond.Orange_Low__c;
                        }
                    }
                }*/

                // Added By Indu
                if (rawVal != null) {
                    try {
                        value = (Decimal) rawVal;
                    } catch (Exception e) {
                        System.debug('Invalid decimal for ' + fieldApi);
                        continue;
                    }

                    if (evaluateCondition(value, cond.Red_Low_Deficient__c)) {
                        level = 'red';
                        matchedRange = cond.Red_Low_Deficient__c;
                    } else if (evaluateCondition(value, cond.Yellow_Medium_Moderate__c)) {
                        level = 'yellow';
                        matchedRange = cond.Yellow_Medium_Moderate__c;
                    } else if (evaluateCondition(value, cond.Green_High_Sufficient__c)) {
                        level = 'green';
                        matchedRange = cond.Green_High_Sufficient__c;
                    } else if (evaluateCondition(value, cond.Orange_Low__c)) {
                        level = 'orange';
                        matchedRange = cond.Orange_Low__c;
                    }
                }

                FieldConditionResult res = new FieldConditionResult();
                res.fieldName = fieldApi;
                res.conditionLevel = level;
                res.value = value;
                res.label = cond.MasterLabel;
                res.matchedKeyword = matchKeyword(cond.MasterLabel, new List<String>(fieldLabelsMap.values()));
                res.matchedRange = matchedRange;
                results.add(res);

                System.debug('Card: ' + cond.MasterLabel + ' (' + fieldApi + '), Value=' + value + ', Level=' + level + ', Range=' + matchedRange);
            }

            CardWrapper wrapper = new CardWrapper();
            wrapper.card = record;
            wrapper.conditions = results;
            wrapper.ownerName = record.Owner != null ? record.Owner.Name : '';
            wrapper.createdDate = record.CreatedDate.format('dd-MMM-yyyy, hh:mm a');
            return wrapper;
        } catch (Exception e) {
            system.debug('Error in getCardDetails: ' + e.getMessage() + '  ' + e.getLineNumber());
            return null;
        }
    }
    

   /* public class FieldConditionResult {
        @AuraEnabled public String fieldName { get; set; }
        @AuraEnabled public String conditionLevel { get; set; }
        @AuraEnabled public Decimal value { get; set; }
    }

    public class CardWrapper {
        @AuraEnabled public Soil_Health_Card__c card { get; set; }
        @AuraEnabled public List<FieldConditionResult> conditions { get; set; }
    }

    private static Decimal safeDecimal(String input) {
        try {
            return Decimal.valueOf(input.replace('>=', '').replace('<', '').replace(',', '').trim());
        } catch (Exception e) {
            System.debug('Failed to parse decimal: ' + input);
            return null;
        }
    }

    @AuraEnabled(cacheable=true)
    public static CardWrapper getCardDetails(Id recordId) {
        try {
            List<Soil_Health_Card_Condition__mdt> conditionList = [
                SELECT DeveloperName,
                       Red_Low_Deficient__c,
                       Yellow_Medium_Moderate__c,
                       Green_High_Sufficient__c,
                       Orange_Low__c
                FROM Soil_Health_Card_Condition__mdt
            ];

            Map<String, Schema.SObjectField> fieldDescribeMap = Schema.SObjectType.Soil_Health_Card__c.fields.getMap();

            Set<String> validFieldNames = new Set<String>();
            for (Soil_Health_Card_Condition__mdt cond : conditionList) {
                String apiField = cond.DeveloperName + '__c';
                if (fieldDescribeMap.containsKey(apiField)) {
                    validFieldNames.add(apiField);
                } else {
                    System.debug('Skipping invalid field: ' + apiField);
                }
            }

            String baseQuery =
                'SELECT Id, Address__c, Address__Street__s, Address__City__s, Address__StateCode__s, ' +
                'Address__CountryCode__s, Address__PostalCode__s, ' +
                'Soil_Sample__r.Sample_Collected_Date__c, Available_Nitrogen_N__c, ' +
                'Farmer_Name__r.Name, Farmer_Name__r.Mobile_Number__c, ' +
                'Farmer_Name__r.Address__Street__s, Farmer_Name__r.Address__City__s, ' +
                'Farmer_Name__r.Address__StateCode__s, Farmer_Name__r.Address__CountryCode__s, ' +
                'Farmer_Name__r.Address__PostalCode__s, Land_Size_Area_acre_ha__c, Soil_Type__c';

            for (String f : validFieldNames) {
                baseQuery += ', ' + f;
            }
            baseQuery += ' FROM Soil_Health_Card__c WHERE Id = :recordId LIMIT 1';

            Soil_Health_Card__c record = (Soil_Health_Card__c) Database.query(baseQuery);

            List<FieldConditionResult> results = new List<FieldConditionResult>();

            for (Soil_Health_Card_Condition__mdt cond : conditionList) {
                String fieldApi = cond.DeveloperName + '__c';
                if (!validFieldNames.contains(fieldApi)) continue;

                Object rawVal = record.get(fieldApi);
                Decimal value;
                try {
                    value = rawVal == null ? 0 : (Decimal) rawVal;
                } catch (Exception e) {
                    System.debug('Skipping field due to type mismatch: ' + fieldApi);
                    continue;
                }

                String level = 'gray'; 
                Boolean hasAnyCondition = false;

                if (!String.isBlank(cond.Red_Low_Deficient__c) && cond.Red_Low_Deficient__c.trim() != '0') {
                    hasAnyCondition = true;
                    Decimal threshold = safeDecimal(cond.Red_Low_Deficient__c);
                    if (threshold != null && value < threshold) {
                        level = 'red';
                    }
                }

                if (level == 'gray' && !String.isBlank(cond.Yellow_Medium_Moderate__c) && cond.Yellow_Medium_Moderate__c.trim() != '0') {
                    hasAnyCondition = true;
                    if (cond.Yellow_Medium_Moderate__c.contains('-')) {
                        String[] range = cond.Yellow_Medium_Moderate__c.split('-');
                        if (range.size() == 2) {
                            Decimal lower = safeDecimal(range[0]);
                            Decimal upper = safeDecimal(range[1]);
                            if (lower != null && upper != null && value >= lower && value <= upper) {
                                level = 'yellow';
                            }
                        }
                    }
                }

                if (level == 'gray' && !String.isBlank(cond.Green_High_Sufficient__c) && cond.Green_High_Sufficient__c.trim() != '0') {
                    hasAnyCondition = true;
                    Decimal threshold = safeDecimal(cond.Green_High_Sufficient__c);
                    if (threshold != null && value >= threshold) {
                        level = 'green';
                    }
                }

                if (level == 'gray' && !String.isBlank(cond.Orange_Low__c) && cond.Orange_Low__c.trim() != '0') {
                    hasAnyCondition = true;
                    Decimal threshold = safeDecimal(cond.Orange_Low__c);
                    if (threshold != null && value >= threshold) {
                        level = 'orange';
                    }
                }

                if (!hasAnyCondition) {
                    level = 'gray';
                }

                FieldConditionResult res = new FieldConditionResult();
                res.fieldName = fieldApi;
                res.conditionLevel = level;
                res.value = value;
                results.add(res);

                System.debug('Evaluated ' + fieldApi + ': Value=' + value + ', Level=' + level);
            }

            CardWrapper wrapper = new CardWrapper();
            wrapper.card = record;
            wrapper.conditions = results;
            return wrapper;
        } catch (Exception e) {
            throw new AuraHandledException('Error in getCardDetails: ' + e.getMessage());
        }
    }*/
    
   
}