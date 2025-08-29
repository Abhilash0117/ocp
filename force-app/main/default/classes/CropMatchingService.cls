public with sharing class CropMatchingService {

    public class CropResult {
        @InvocableVariable(label = 'Formatted Crops')
        public String formattedCrops;
    }

    public class CropInputWrapper {
        @InvocableVariable(label='Crop IDs')
        public List<Id> cropIds;

        @InvocableVariable(label='Language Code')
        public String languageCode;
    }

    @InvocableMethod(label = 'Get Formatted Crops')
    public static List<CropResult> getFormattedCropsByIds(List<CropInputWrapper> inputs) {
        List<CropResult> results = new List<CropResult>();
        Boolean isFirst = true;
        if (inputs == null || inputs.isEmpty()) {
            CropResult res = new CropResult();
            res.formattedCrops = 'No input provided.';
            results.add(res);
            return results;
        }
        
        CropInputWrapper input = inputs[0];
        List<Id> cropIds = input.cropIds;
        String languageCode = input.languageCode;
        
        if (cropIds == null || cropIds.isEmpty()) {
            CropResult res = new CropResult();
            res.formattedCrops = 'No crop IDs provided.';
            results.add(res);
            return results;
        }
        
        List<Crop__c> crops = [
            SELECT Id, Name, District__c, State__c, Market__c, Modal_Price__c, Arrival_Date__c
            FROM Crop__c
            WHERE Id IN :cropIds
        ];
        
        if (crops.isEmpty()) {
            CropResult res = new CropResult();
            res.formattedCrops = 'No crops found for given IDs.';
            results.add(res);
            return results;
        }
        
        List<Bot_Translation__mdt> templateList = [
            SELECT en_US__c, hi_IN__c, kn_IN__c, mr_IN__c, gu_IN__c, pa_IN__c, te_IN__c
            FROM Bot_Translation__mdt
            WHERE DeveloperName = 'CropTemplate'
            LIMIT 1
        ];
        
        if (templateList.isEmpty()) {
            CropResult res = new CropResult();
            res.formattedCrops = 'Translation template not found.';
            results.add(res);
            return results;
        }
        
        Bot_Translation__mdt translation = templateList[0];
        
        Set<String> validFields = new Set<String>{
            'en_US__c', 'hi_IN__c', 'kn_IN__c', 'mr_IN__c', 'gu_IN__c', 'te_IN__c', 'pa_IN__c'
        };
        
        String fieldName = languageCode + '__c';
        if (!validFields.contains(fieldName)) {
            fieldName = 'en_US__c'; // fallback to English
        }
        
        String template = (String) translation.get(fieldName);
        if (String.isBlank(template)) {
            template = (String) translation.get('en_US__c');
        }
        if (String.isBlank(template)) {
            // Final fallback template string to avoid null pointer
            template = 'Crop: {!CropRecord.CropName},Modal Price :{!CropRecord.Modal_Price}, Date: {!CropRecord.Date}, District: {!CropRecord.District}, Market: {!CropRecord.Market}';
        }
        
        //System.debug('Template used: ' + template);
        //System.debug('Number of crops fetched: ' + crops.size());
        
        String allFormatted = '';
        for (Crop__c c : crops) {
            String formatted = template;
            //System.debug(c.Modal_Price__c);
            
            formatted = formatted
                .replace('{!CropRecord.CropName}', c.Name != null ? c.Name : '')
                .replace('{!CropRecord.Modal_Price}', c.Modal_Price__c != null ? String.valueof(c.Modal_Price__c) : 'Price Not Available')
                .replace('{!CropRecord.Date}', c.Arrival_Date__c != null ? String.valueOf(c.Arrival_Date__c) : '')
                .replace('{!CropRecord.District}', c.District__c != null ? c.District__c : '')
                .replace('{!CropRecord.Market}', c.Market__c != null ? c.Market__c : '');
            
            if (isFirst) {
        allFormatted += formatted;  // Only the first one gets starting newline
        isFirst = false;
    } else {
        allFormatted += '\n\n' + formatted;  // Others get two line breaks between
    }
        }
        
        CropResult res = new CropResult();
        res.formattedCrops =  allFormatted + '\n'; 
        results.add(res);
        System.debug(results);
        return results;
    }
}