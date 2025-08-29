/**
 * Class Name     : CropRecordProcessor
 * Author         : Umesh Dadhaniya
 * Created Date   : 09-June-2025
 * Purpose        : 
 *   - Processes a list of Crop records retrieved from an external API (data.gov.in)
 *   - Inserts Crop__c records in chunks (default 5,000 per batch)
 *   - Implements Queueable Apex with chaining to handle more than 10,000 records
 * 
 * Notes:
 *   - This class is invoked by CropAPIImporter after deserializing API JSON.
 *   - Custom object: Crop__c
 *   - Handles null checks, date parsing, and currency parsing.
 *   - Chunking is handled using startIndex and CHUNK_SIZE to respect governor limits.
 */
public class CropRecordProcessor implements Queueable, Database.AllowsCallouts {

    private List<CropAPIWrapper.CropRecord> records;
    private Integer startIndex;
    private static final Integer CHUNK_SIZE = 5000;

    public CropRecordProcessor(List<CropAPIWrapper.CropRecord> records, Integer startIndex) {
        this.records = records;
        this.startIndex = startIndex;
    }

    public void execute(QueueableContext context) {
        List<Crop__c> cropsToInsert = new List<Crop__c>();
        Integer endIndex = Math.min(startIndex + CHUNK_SIZE, records.size());

        for (Integer i = startIndex; i < endIndex; i++) {
            CropAPIWrapper.CropRecord rec = records[i];
            if (rec == null || String.isBlank(rec.commodity)) continue;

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

            cropsToInsert.add(crop);
        }

        if (!cropsToInsert.isEmpty()) {
            insert cropsToInsert;
        }

        if (endIndex < records.size()) {
            System.enqueueJob(new CropRecordProcessor(records, endIndex));
        }
    }

    private static Decimal parseToDecimal(String input) {
        if (String.isBlank(input)) return null;
        try {
            return Decimal.valueOf(input.trim());
        } catch (Exception e) {
            System.debug('Decimal parse error: ' + input);
            return null;
        }
    }
}