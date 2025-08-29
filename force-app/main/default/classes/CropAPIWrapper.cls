/**
 * Class Name     : CropAPIWrapper
 * Author         : Umesh Dadhaniya
 * Created Date   : 09-June-2025
 * Purpose        : 
 *   - Wrapper class to map JSON structure from crop API
 *   - Contains inner classes for CropApiResponse and CropRecord
 */

public class CropAPIWrapper {
    
    public class CropApiResponse {
        public List<CropRecord> records;
    }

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
}