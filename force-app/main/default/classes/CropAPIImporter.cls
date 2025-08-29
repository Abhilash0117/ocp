/**
 * Class Name     : CropAPIImporter
 * Author         : Umesh Dadhaniya
 * Created Date   : 09-June-2025
 * Purpose        : 
 *   - To fetch crop pricing data from the external API (data.gov.in)
 *   - Deserialize the JSON response
 *   - Insert corresponding records into the Crop__c custom object
 * 
 * Notes:
 *   - Endpoint and limit are managed via Custom Metadata (Crop_API_Settings__mdt)
 *   - Requires Remote Site Setting for https://api.data.gov.in
 *   - Can be executed via Anonymous Apex or Scheduled Apex
 **/

public class CropAPIImporter {
    
    @future(callout=true)
    public static void importCropsFromAPI() {
        try {
            Crop_API_Settings__mdt config = [
                SELECT Endpoint__c, Limit__c 
                FROM Crop_API_Settings__mdt 
                WHERE DeveloperName = 'Default' 
                LIMIT 1
            ];

            String endpoint = config.Endpoint__c + '&limit=' + config.Limit__c;

            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod('GET');

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {
                CropAPIWrapper.CropApiResponse apiRes = (CropAPIWrapper.CropApiResponse)
                    JSON.deserialize(res.getBody(), CropAPIWrapper.CropApiResponse.class);
                system.debug('apiRes-->'+ apiRes );

                List<CropAPIWrapper.CropRecord> allRecords = apiRes.records;
                 system.debug('allRecords-->'+ allRecords.size() );

                if (!allRecords.isEmpty()) {
                    System.enqueueJob(new CropRecordProcessor(allRecords, 0));
                }
            } else {
                System.debug('Callout failed: ' + res.getStatusCode() + ' - ' + res.getBody());
            }

        } catch (Exception e) {
            System.debug('Exception during API fetch: ' + e.getMessage());
        }
    }

    /*@future(callout=true)
    public static void importCropsFromAPI() {
        try {
            Crop_API_Settings__mdt config = [
                SELECT Endpoint__c, Limit__c 
                FROM Crop_API_Settings__mdt 
                WHERE DeveloperName = 'Default' 
                LIMIT 1
            ];

            String endpoint = config.Endpoint__c + '&limit=' + config.Limit__c;

            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod('GET');

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {
                CropAPIWrapper.CropApiResponse apiRes = (CropAPIWrapper.CropApiResponse)
                    JSON.deserialize(res.getBody(), CropAPIWrapper.CropApiResponse.class);

                List<Crop__c> allCrops = new List<Crop__c>();

                for (CropAPIWrapper.CropRecord rec : apiRes.records) {
                    if (rec == null || String.isBlank(rec.commodity)) continue;

                    Crop__c crop = new Crop__c();
                    crop.State__c     = rec.state != null ? rec.state.trim() : null;
                    crop.District__c  = rec.district != null ? rec.district.trim() : null;
                    crop.Market__c    = rec.market != null ? rec.market.trim() : null;
                    crop.Name         = rec.commodity != null ? rec.commodity.trim() : null;
                    crop.Variety__c   = rec.variety != null ? rec.variety.trim() : null;
                    crop.Grade__c     = rec.grade != null ? rec.grade.trim() : null;

                    if (!String.isBlank(rec.arrival_date)) {
                        try {
                            crop.Arrival_Date__c = Date.parse(rec.arrival_date);
                        } catch (Exception e) {
                            System.debug('Invalid date: ' + rec.arrival_date);
                        }
                    }

                    crop.Min_Price__c   = parseToDecimal(rec.min_price);
                    crop.Max_Price__c   = parseToDecimal(rec.max_price);
                    crop.Modal_Price__c = parseToDecimal(rec.modal_price);

                    allCrops.add(crop);
                }

                if (!allCrops.isEmpty()) {
                    Integer batchSize = 500;
                    Integer totalSize = allCrops.size();

                    for (Integer i = 0; i < totalSize; i += batchSize) {
                        Integer toIndex = Math.min(i + batchSize, totalSize);

                        List<Crop__c> chunk = new List<Crop__c>();
                        for (Integer j = i; j < toIndex; j++) {
                            chunk.add(allCrops[j]);
                        }

                        System.enqueueJob(new CropInsertQueueable(chunk));
                    }

                    System.debug('Queued total: ' + allCrops.size());
                } else {
                    System.debug('No valid crop records found.');
                }

            } else {
                System.debug('HTTP Error: ' + res.getStatusCode() + ' - ' + res.getBody());
            }

        } catch (Exception ex) {
            System.debug('Exception: ' + ex.getMessage());
        }
    }

    private static Decimal parseToDecimal(String input) {
        if (String.isBlank(input)) return null;
        try {
            return Decimal.valueOf(input.trim());
        } catch (Exception e) {
            System.debug('Invalid decimal: ' + input);
            return null;
        }
    }*/


    /*@future(callout=true)
    public static void importCropsFromAPI() {
        try {
            Crop_API_Settings__mdt config = [
                SELECT Endpoint__c, Limit__c 
                FROM Crop_API_Settings__mdt 
                WHERE DeveloperName = 'Default' 
                LIMIT 1
            ];

            String endpoint = config.Endpoint__c + '&limit=' + config.Limit__c;

            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod('GET');

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {
                CropAPIWrapper.CropApiResponse apiRes = (CropAPIWrapper.CropApiResponse) 
                    JSON.deserialize(res.getBody(), CropAPIWrapper.CropApiResponse.class);

                List<Crop__c> cropsToInsert = new List<Crop__c>();

                for (CropAPIWrapper.CropRecord rec : apiRes.records) {
                    if (rec == null || String.isBlank(rec.commodity)) continue;

                    Crop__c crop = new Crop__c();
                    crop.State__c = rec.state != null ? rec.state.trim() : null;
                    crop.District__c = rec.district != null ? rec.district.trim() : null;
                    crop.Market__c = rec.market != null ? rec.market.trim() : null;
                    crop.Name = rec.commodity != null ? rec.commodity.trim() : null;
                    crop.Variety__c = rec.variety != null ? rec.variety.trim() : null;
                    crop.Grade__c = rec.grade != null ? rec.grade.trim() : null;

                    if (!String.isBlank(rec.arrival_date)) {
                        try {
                            crop.Arrival_Date__c = Date.parse(rec.arrival_date);
                        } catch (Exception e) {
                            System.debug('Invalid date: ' + rec.arrival_date);
                        }
                    }

                    crop.Min_Price__c = parseToDecimal(rec.min_price);
                    crop.Max_Price__c = parseToDecimal(rec.max_price);
                    crop.Modal_Price__c = parseToDecimal(rec.modal_price);

                    cropsToInsert.add(crop);
                }

                if (!cropsToInsert.isEmpty()) {
                    insert cropsToInsert;
                    System.debug('Inserted: ' + cropsToInsert.size());
                } else {
                    System.debug('No records to insert');
                }

            } else {
                System.debug('HTTP Error: ' + res.getStatusCode() + ' - ' + res.getBody());
            }

        } catch (Exception ex) {
            System.debug('Exception: ' + ex.getMessage());
        }
    }

    private static Decimal parseToDecimal(String input) {
        if (String.isBlank(input)) return null;
        try {
            return Decimal.valueOf(input.trim());
        } catch (Exception e) {
            System.debug('Invalid decimal: ' + input);
            return null;
        }
    }*/
}