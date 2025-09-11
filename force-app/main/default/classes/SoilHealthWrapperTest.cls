/**
* Author: Indu C R
*/

@IsTest
public class SoilHealthWrapperTest {

    @IsTest
    static void testSoilHealthWrapperParse() {
        // Build a JSON string with all nested structures
        String jsonInput = '{'
            + '"source": "Soil Sample",'
            + '"testDetails": {'
                + '"id": "T001",'
                + '"externalId": "EXT123",'
                + '"qrCode": "QR001",'
                + '"sampledAt": "2025-09-01T10:00:00Z",'
                + '"completedAt": "2025-09-02T12:00:00Z",'
                + '"recommendationSource": "System",'
                + '"results": {'
                    + '"powerOfHydrogen": {"value": "7.2", "unit": "pH"},'
                    + '"nitrogen": {"value": "25", "unit": "kg/ha"},'
                    + '"phosphorus": {"value": "12", "unit": "kg/ha"},'
                    + '"potassium": {"value": "30", "unit": "kg/ha"},'
                    + '"boron": {"value": "0.5", "unit": "mg/kg"},'
                    + '"iron": {"value": "4.5", "unit": "mg/kg"},'
                    + '"sulphur": {"value": "15", "unit": "mg/kg"},'
                    + '"copper": {"value": "0.3", "unit": "mg/kg"},'
                    + '"zinc": {"value": "1.2", "unit": "mg/kg"},'
                    + '"electricalConductivity": {"value": "1.1", "unit": "dS/m"},'
                    + '"organicCarbon": {"value": "0.8", "unit": "%"},'
                    + '"organicMatter": {"value": "1.5", "unit": "%"},'
                    + '"carbonStock": {"value": "12", "unit": "t/ha"},'
                    + '"bulkDensity": {"value": "1.3", "unit": "g/cm3"},'
                    + '"manganese": {"value": "2.1", "unit": "mg/kg"},'
                    + '"soilHealthIndex": {"value": "75", "unit": "index"},'
                    + '"soilDepth": {"value": "20", "unit": "cm"}'
                + '},'
                + '"recommendations": {'
                    + '"combination1": [{"name": "Urea", "quantity": "50", "unit": "kg"}],'
                    + '"combination2": [{"name": "DAP", "quantity": "20", "unit": "kg"}],'
                    + '"combination3": [{"name": "MOP", "quantity": "30", "unit": "kg"}],'
                    + '"micronutrient": [{"name": "Zinc", "quantity": "5", "unit": "kg"}],'
                    + '"soilConditioner": [{"name": "Gypsum", "quantity": "10", "unit": "kg"}],'
                    + '"reclamation": [{"name": "Lime", "value": "25", "unit": "kg"}]'
                + '}'
            + '},'
            + '"farmer": {'
                + '"id": "F001",'
                + '"name": "John Doe",'
                + '"phone": "9876543210",'
                + '"address": "Village A"'
            + '},'
            + '"plot": {'
                + '"id": "P001",'
                + '"plotReferenceCode": "PRC001",'
                + '"address": "Farm Address",'
                + '"area": 100,'
                + '"soilType": "Loamy",'
                + '"surveyNo": "S123",'
                + '"location": {'
                    + '"type": "Polygon",'
                    + '"coordinates": [[[77.5946, 12.9716], [77.5947, 12.9717], [77.5948, 12.9718]]]'
                + '}'
            + '},'
            + '"testCentre": {'
                + '"id": "TC001",'
                + '"name": "Test Lab A",'
                + '"address": "City B"'
            + '}'
        + '}';
        
         // Call parse method
        SoilHealthWrapper wrapper = SoilHealthWrapper.parse(jsonInput);
    }
}