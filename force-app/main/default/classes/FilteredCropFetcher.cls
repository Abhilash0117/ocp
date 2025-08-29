/**
 * Class Name     : FilteredCropFetcher
 * Author         : Umesh Dadhaniya
 * Created Date   : [09-June-2025]
 * Purpose        : 
 *    - This class fetches filtered crop data from the external API (data.gov.in) based on State and District.
 *    - It parses the API response and upserts records into the Crop__c custom object using a composite key.
 *    - The External_Crop_Key__c field (External ID + Unique) is used to prevent duplicates during upsert.
 *    - Deduplicates input data before upsert to avoid "Duplicate external id" errors.
 *
 * Integration Details:
 *    - Uses Custom Metadata: Crop_API_Configuration_State_District__mdt
 *    - API Parameters: stateName, districtName
 *    - External ID Field: Crop__c.External_Crop_Key__c
 *    - Navigation: Triggered from LWC with redirection to Crop__c list view
 *
 */
public with sharing class FilteredCropFetcher {

      public class CropRecord {
        public String state;
        public String district;
        public String market;
        public String commodity;
        public String variety;
        public String grade;
        public String arrival_date;
        public String min_price;
        public String max_price;
        public String modal_price;
    }

    public class CropApiResponse {
        public List<CropRecord> records;
    }
    
    @AuraEnabled(cacheable=true)
    public static Map<String, List<String>> getStateDistrictMap() {
        Map<String, List<String>> stateDistrictMap = new Map<String, List<String>>();

        for (Crop_State_And_District__mdt record : [
            SELECT MasterLabel, District__c FROM Crop_State_And_District__mdt
        ]) {
            if (String.isNotBlank(record.District__c)) {
                List<String> districts = new List<String>();
                for (String d : record.District__c.split(',')) {
                    districts.add(d.trim());
                }
                stateDistrictMap.put(record.MasterLabel, districts);
            }
        }

        return stateDistrictMap;
    }

    @AuraEnabled
    public static void fetchAndUpsertCropData(String stateName, String districtName) {
        try {
            Crop_API_Configuration_State_District__mdt config = [
                SELECT Base_URL__c, API_Key__c, Full_URL_Template__c
                FROM Crop_API_Configuration_State_District__mdt
                WHERE DeveloperName = 'Default'
                LIMIT 1
            ];

            String stateEncoded = EncodingUtil.urlEncode(stateName, 'UTF-8');
            String districtEncoded = EncodingUtil.urlEncode(districtName, 'UTF-8');

            String fullUrl = config.Full_URL_Template__c
                .replace('{BASE_URL}', config.Base_URL__c)
                .replace('{API_KEY}', config.API_Key__c)
                .replace('{STATE}', stateEncoded)
                .replace('{DISTRICT}', districtEncoded);

            HttpRequest req = new HttpRequest();
            req.setEndpoint(fullUrl);
            req.setMethod('GET');

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {
                CropApiResponse apiRes = (CropApiResponse) JSON.deserialize(res.getBody(), CropApiResponse.class);

                if (apiRes != null && apiRes.records != null && !apiRes.records.isEmpty()) {

                    Map<String, Crop__c> cropMap = new Map<String, Crop__c>();

                    for (CropRecord rec : apiRes.records) {
                        if (String.isBlank(rec.commodity)) continue;

                        String key = buildKey(rec.state, rec.district, rec.commodity);
                        if (cropMap.containsKey(key)) continue;

                        Crop__c crop = new Crop__c();
                        crop.State__c = rec.state;
                        crop.District__c = rec.district;
                        crop.Market__c = rec.market;
                        crop.Name = rec.commodity;
                        crop.Variety__c = rec.variety;
                        crop.Grade__c = rec.grade;

                        try {
                            if (!String.isBlank(rec.arrival_date)) {
                                crop.Arrival_Date__c = Date.parse(rec.arrival_date);
                            }
                        } catch (Exception e) {
                            System.debug('Date parse error: ' + rec.arrival_date);
                        }

                        crop.Min_Price__c = parseToDecimal(rec.min_price);
                        crop.Max_Price__c = parseToDecimal(rec.max_price);
                        crop.Modal_Price__c = parseToDecimal(rec.modal_price);

                        crop.External_Crop_Key__c = key;

                        cropMap.put(key, crop);
                    }

                    List<Crop__c> toUpsert = cropMap.values();

                    if (!toUpsert.isEmpty()) {
                        System.debug('Upserting unique crop records: ' + toUpsert.size());
                        upsert toUpsert External_Crop_Key__c;
                    } else {
                        System.debug('No valid crop records found to upsert.');
                    }

                } else {
                    System.debug('️API returned no crop records.');
                }

            } else {
                System.debug('API Error: ' + res.getStatusCode() + ' - ' + res.getBody());
            }

        } catch (Exception e) {
            System.debug('Exception in fetchAndUpsertCropData: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Crop__c> getCropData(String state, String district) {
        return [
            SELECT Id, Name, Market__c, Variety__c, Grade__c, Arrival_Date__c,
                   Min_Price__c, Max_Price__c, Modal_Price__c,LastModifiedDate
            FROM Crop__c
            WHERE State__c = :state AND District__c = :district
        ];
    }

    private static Decimal parseToDecimal(String input) {
        if (String.isBlank(input)) return null;
        try {
            return Decimal.valueOf(input.trim());
        } catch (Exception e) {
            System.debug('Invalid decimal: ' + input);
            return null;
        }
    }

    private static String buildKey(String state, String district, String name) {
        return (state + '|' + district + '|' + name).toLowerCase().trim();
    }

   /* public class CropRecord {
        public String state;
        public String district;
        public String market;
        public String commodity;
        public String variety;
        public String grade;
        public String arrival_date;
        public String min_price;
        public String max_price;
        public String modal_price;
    }

    public class CropApiResponse {
        public List<CropRecord> records;
    }

    @AuraEnabled
    public static void fetchAndUpsertCropData(String stateName, String districtName) {
        try {
            Crop_API_Configuration_State_District__mdt config = [
                SELECT Base_URL__c, API_Key__c, Full_URL_Template__c
                FROM Crop_API_Configuration_State_District__mdt
                WHERE DeveloperName = 'Default'
                LIMIT 1
            ];

            String stateEncoded = EncodingUtil.urlEncode(stateName, 'UTF-8');
            String districtEncoded = EncodingUtil.urlEncode(districtName, 'UTF-8');
            String fullUrl = config.Full_URL_Template__c
                .replace('{BASE_URL}', config.Base_URL__c)
                .replace('{API_KEY}', config.API_Key__c)
                .replace('{STATE}', stateEncoded)
                .replace('{DISTRICT}', districtEncoded);

            HttpRequest req = new HttpRequest();
            req.setEndpoint(fullUrl);
            req.setMethod('GET');

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {
                CropApiResponse apiRes = (CropApiResponse) JSON.deserialize(res.getBody(), CropApiResponse.class);

                if (apiRes != null && apiRes.records != null) {
                    List<Crop__c> incomingCrops = new List<Crop__c>();

                    for (CropRecord rec : apiRes.records) {
                        if (String.isBlank(rec.commodity)) continue;

                        Crop__c crop = new Crop__c();
                        crop.State__c = rec.state;
                        crop.District__c = rec.district;
                        crop.Market__c = rec.market;
                        crop.Name = rec.commodity;
                        crop.Variety__c = rec.variety;
                        crop.Grade__c = rec.grade;

                        try {
                            if (!String.isBlank(rec.arrival_date)) {
                                crop.Arrival_Date__c = Date.parse(rec.arrival_date);
                            }
                        } catch (Exception e) {
                            System.debug('Invalid date: ' + rec.arrival_date);
                        }

                        crop.Min_Price__c = parseToDecimal(rec.min_price);
                        crop.Max_Price__c = parseToDecimal(rec.max_price);
                        crop.Modal_Price__c = parseToDecimal(rec.modal_price);

                        incomingCrops.add(crop);
                    }

                    Set<String> incomingKeys = new Set<String>();
                    for (Crop__c crop : incomingCrops) {
                        String key = buildKey(crop.State__c, crop.District__c, crop.Name);
                        incomingKeys.add(key);
                    }

                    List<Crop__c> existingCrops = [
                        SELECT Id, State__c, District__c, Name
                        FROM Crop__c
                        WHERE State__c != null AND District__c != null AND Name != null
                    ];

                    Map<String, Crop__c> existingCropMap = new Map<String, Crop__c>();
                    for (Crop__c existing : existingCrops) {
                        String key = buildKey(existing.State__c, existing.District__c, existing.Name);
                        if (incomingKeys.contains(key)) {
                            existingCropMap.put(key, existing);
                        }
                    }

                    List<Crop__c> toInsert = new List<Crop__c>();
                    Map<Id, Crop__c> toUpdateMap = new Map<Id, Crop__c>();

                    for (Crop__c crop : incomingCrops) {
                        String key = buildKey(crop.State__c, crop.District__c, crop.Name);
                        if (existingCropMap.containsKey(key)) {
                            crop.Id = existingCropMap.get(key).Id;
                            toUpdateMap.put(crop.Id, crop); 
                        } else {
                            toInsert.add(crop);
                        }
                    }

                    System.debug('Records to Insert: ' + toInsert.size());
                    System.debug('Records to Update: ' + toUpdateMap.size());

                    if (!toInsert.isEmpty()) insert toInsert;
                    if (!toUpdateMap.isEmpty()) update toUpdateMap.values();
                }

            } else {
                System.debug('Callout failed: ' + res.getStatusCode() + ' - ' + res.getBody());
            }

        } catch (Exception e) {
            System.debug('Exception in fetchAndUpsertCropData: ' + e.getMessage());
        }
    }

    private static Decimal parseToDecimal(String input) {
        if (String.isBlank(input)) return null;
        try {
            return Decimal.valueOf(input.trim());
        } catch (Exception e) {
            return null;
        }
    }

    private static String buildKey(String state, String district, String name) {
        return (state + '|' + district + '|' + name).toLowerCase().trim();
    }*/
}