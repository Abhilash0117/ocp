/**
* Author: Indu C R
*/

@RestResource(urlMapping='/sendLeadSourceDetails')
global without sharing class SoilHealthCardUpdation {
	
    public class ValidationException extends Exception {}
    
    @HttpPost
    global static void doPost() {
        RestRequest request = RestContext.request;
        RestResponse response = RestContext.response;

        try {
            // 1. Parse
            SoilHealthWrapper wrapper = parseRequest(request);

            // 2. Validate
            List<String> errors = validate(wrapper);
            if (!errors.isEmpty()) {
                response.statusCode = 400;
                response.responseBody = Blob.valueOf(JSON.serialize(new Map<String, Object>{'error' => 'Validation failed', 'details' => errors}));
                return;
            }

            // 3. Process
            Map<String, Object> result = process(wrapper);

            // Success Response
            response.statusCode = 200;
            response.responseBody = Blob.valueOf(JSON.serialize(result));

        } catch (ValidationException vex) {
            response.statusCode = 400;
            response.responseBody = Blob.valueOf(
                JSON.serialize(new Map<String, Object>{
                    'error' => 'Validation failed',
                    'message' => vex.getMessage()
                })
            );
            sendExceptionEmail('Validation Error: ' + vex.getMessage(), response.statusCode);
        }catch (JSONException ex) {
            response.statusCode = 400;
            response.responseBody = Blob.valueOf(
                '{"error":"Request body does not match expected structure"}'
            );
            sendExceptionEmail('JSON Error: ' + ex.getMessage(), response.statusCode);
        } catch (DmlException dmlEx) {
            response.statusCode = 500;
            response.responseBody = Blob.valueOf(
                '{"error":"Database operation failed: ' + dmlEx.getMessage() + '"}'
            );
            sendExceptionEmail('Database operation failed: ' + dmlEx.getMessage(), response.statusCode);
        } catch (Exception ex) {
            response.statusCode = 500;
            response.responseBody = Blob.valueOf(
                JSON.serialize(new Map<String, Object>{
                    'error' => 'Unexpected error',
                    'message' => ex.getMessage()
                })
            );
            sendExceptionEmail('Unexpected error: ' + ex.getMessage(), response.statusCode);
        }
    }
    
    private static void throwValidationError(String message) {
        throw new ValidationException(message);
    }
    
    private static void validateTypes(Map<String, Object> payload) {
        // ---- Top level ----
        if (payload.containsKey('source') && !(payload.get('source') instanceof String)) {
            throwValidationError('source must be a string');
        }
    
        if (payload.containsKey('farmer')) {
            Map<String, Object> farmer = (Map<String, Object>) payload.get('farmer');
            if (!(farmer.get('id') instanceof String)) throwValidationError('farmer.id must be a string');
            if (!(farmer.get('name') instanceof String)) throwValidationError('farmer.name must be a string');
            if (!(farmer.get('phone') instanceof String)) throwValidationError('farmer.phone must be a string');
            if (!(farmer.get('address') instanceof String)) throwValidationError('farmer.address must be a string');
        }
    
        if (payload.containsKey('plot')) {
            Map<String, Object> plot = (Map<String, Object>) payload.get('plot');
            if (!(plot.get('id') instanceof String)) throwValidationError('plot.id must be a string');
            if (!(plot.get('plotReferenceCode') instanceof String)) throwValidationError('plot.plotReferenceCode must be a string');
            if (!(plot.get('address') instanceof String)) throwValidationError('plot.address must be a string');
            if (!(plot.get('area') instanceof Decimal) && !(plot.get('area') instanceof Integer)) {
                throwValidationError('"plot.area" must be a number');
            }
            if (!(plot.get('areaUnit') instanceof String)) throwValidationError('plot.areaUnit must be a string');
            if (!(plot.get('soilType') instanceof String)) throwValidationError('plot.soilType must be a string');
            if (!(plot.get('surveyNo') instanceof String)) throwValidationError('plot.surveyNo must be a string');
        
            if (plot.containsKey('location')) {
                Map<String, Object> location = (Map<String, Object>) plot.get('location');
        
                if (!(location.get('type') instanceof String) || location.get('type') != 'Polygon') {
                    throwValidationError('plot.location.type must be Polygon');
                }
        
                if (!(location.get('coordinates') instanceof List<Object>)) {
                    throwValidationError('plot.location.coordinates must be a list');
                } else {
                    List<Object> outerList = (List<Object>) location.get('coordinates');
                    for (Object ring : outerList) {
                        if (!(ring instanceof List<Object>)) {
                            throwValidationError('plot.location.coordinates must be a list of lists');
                        }
                        List<Object> coordList = (List<Object>) ring;
                        for (Object coord : coordList) {
                            if (!(coord instanceof List<Object>)) {
                                throwValidationError('plot.location.coordinates must contain lists of coordinate pairs');
                            }
                            List<Object> pair = (List<Object>) coord;
                            if (pair.size() != 2) {
                                throwValidationError('plot.location.coordinates must contain [longitude, latitude] pairs');
                            }
                            if (!(pair.get(0) instanceof Decimal) && !(pair.get(0) instanceof Double)) {
                                throwValidationError('plot.location.coordinates longitude must be a number');
                            }
                            if (!(pair.get(1) instanceof Decimal) && !(pair.get(1) instanceof Double)) {
                                throwValidationError('plot.location.coordinates latitude must be a number');
                            }
                        }
                    }
                }
            }
        }
    
        if (payload.containsKey('testCentre')) {
            Map<String, Object> centre = (Map<String, Object>) payload.get('testCentre');
            if (!(centre.get('id') instanceof String)) throwValidationError('testCentre.id must be a string');
            if (!(centre.get('code') instanceof String)) throwValidationError('testCentre.code must be a string');
            if (!(centre.get('name') instanceof String)) throwValidationError('testCentre.name must be a string');
            if (!(centre.get('address') instanceof String)) throwValidationError('testCentre.address must be a string');
        }
    
        if (payload.containsKey('testDetails')) {
            Map<String, Object> details = (Map<String, Object>) payload.get('testDetails');
            if (!(details.get('id') instanceof String)) throwValidationError('testDetails.id must be a string');
            if (!(details.get('qrCode') instanceof String)) throwValidationError('testDetails.qrCode must be a string');
            if (!(details.get('crop') instanceof String)) throwValidationError('testDetails.crop must be a string');
    
            // Example: nested "results"
            if (details.containsKey('results')) {
                Map<String, Object> results = (Map<String, Object>) details.get('results');
                if (results.containsKey('powerOfHydrogen')) {
                    Map<String, Object> ph = (Map<String, Object>) results.get('powerOfHydrogen');
                    if (!(ph.get('value') instanceof String)) throwValidationError('testDetails.results.powerOfHydrogen.value must be a string');
                }
            }
    
            // Example: recommendations should be maps of lists
            if (details.containsKey('recommendations')) {
                Map<String, Object> recs = (Map<String, Object>) details.get('recommendations');
                for (String key : recs.keySet()) {
                    if (!(recs.get(key) instanceof List<Object>)) {
                        throwValidationError('testDetails.recommendations' + key + 'must be a list');
                    }
                }
            }
        }
    }

    // Parsing
    private static SoilHealthWrapper parseRequest(RestRequest request) {
        if (request.requestBody == null || String.isBlank(request.requestBody.toString())) {
            throw new IllegalArgumentException('Empty request body');
        }
    
        String raw = request.requestBody.toString();
    
        // Deserialize into generic Map
        Map<String, Object> payload;
        try {
            payload = (Map<String, Object>) JSON.deserializeUntyped(raw);
        } catch (Exception e) {
            throw new IllegalArgumentException('Malformed JSON');
        }
    
        // Define allowed top-level keys
        Set<String> allowed = new Set<String>{'source', 'testDetails', 'farmer', 'plot', 'testCentre'};
    
        // Check for unexpected keys
        for (String key : payload.keySet()) {
            if (!allowed.contains(key)) {
                throw new IllegalArgumentException('Invalid request key: ' + key);
            }
        }
        
        Map<String, Object> payload1 = (Map<String, Object>) JSON.deserializeUntyped(raw);
		validateTypes(payload1);
    
        // Deserialize into typed wrapper
        try {
            return (SoilHealthWrapper) JSON.deserialize(raw, SoilHealthWrapper.class);
        } catch (Exception ex) {
            throw new IllegalArgumentException('Request body does not match expected structure');
        }
    }

    // Validation
    private static List<String> validate(SoilHealthWrapper wrapper) {
        List<String> errors = new List<String>();

        if (wrapper == null) {
            errors.add('Request body cannot be null');
            return errors;
        }
        
        if (String.isBlank(wrapper.source)) {
            errors.add('Field source is required');
        }
        
        if (wrapper.testDetails == null) {
            errors.add('Field testDetails is required');
        } else {
            if (String.isBlank(wrapper.testDetails.id)) {
                errors.add('Field testDetails.id is required');
            }
            if (String.isBlank(wrapper.testDetails.sampledAt)) {
                errors.add('Field testDetails.sampledAt is required');
            }
        }
        
        if (wrapper.farmer == null) {
            errors.add('Field farmer is required');
        }else {
            if (String.isBlank(wrapper.farmer.id)) {
                errors.add('Field farmer.id is required');
            }
        }
        
        if (wrapper.plot == null) {
            errors.add('Field plot is required');
        }
        
        if (wrapper.testCentre == null) {
            errors.add('Field testCentre is required');
        }

        return errors;
    }

    // Processing
    private static Map<String, Object> process(SoilHealthWrapper wrapper) {
        Map<String, Object> result = new Map<String, Object>();

        // 1. Upsert Farmer
        List<Id> farmerIds = upsertFarmers(new List<SoilHealthWrapper>{wrapper}, wrapper.source);
        Id farmerId = !farmerIds.isEmpty() ? farmerIds[0] : null;

        // 2. Upsert Soil Sample
        List<Id> soilSampleIds = upsertSoilSample(new List<SoilHealthWrapper>{wrapper}, farmerId, wrapper.source);
        Id soilSampleId = !soilSampleIds.isEmpty() ? soilSampleIds[0] : null;

        // 3. Upsert Soil Health Card
        Id soilHealthCardId = upsertSoilHealthCard(soilSampleId, wrapper.testDetails.results, wrapper.testDetails.recommendations, wrapper.testDetails, wrapper.source, farmerId);

        result.put('success', true);
        result.put('farmerId', farmerId);
        result.put('soilSampleId', soilSampleId);
        result.put('soilHealthCardId', soilHealthCardId);
        return result;
    }

    public class AddressParser {
        public String street;
        public String city;
        public String state;
        public String postalCode;
        public String country;
        
        public AddressParser parse(String fullAddress) {
            AddressParser addr = new AddressParser();
            if (String.isBlank(fullAddress)) return addr;
            
            List<String> parts = fullAddress.split(',');
            for (Integer i = 0; i < parts.size(); i++) {
                parts[i] = parts[i].trim();
            }
            
            if (parts.size() < 4) {
                addr.street = fullAddress;
                return addr;
            }
            
            addr.country = parts[parts.size() - 1];
            
            String stateAndPin = parts[parts.size() - 2];
            List<String> statePinParts = stateAndPin.split(' ');
            if (statePinParts.size() > 1) {
                addr.postalCode = statePinParts[statePinParts.size() - 1];
                String stateOnly = '';
                for (Integer i = 0; i < statePinParts.size() - 1; i++) {
                    stateOnly += (i > 0 ? ' ' : '') + statePinParts[i];
                }
                addr.state = stateOnly;
            } else {
                addr.state = stateAndPin;
            }
            
            addr.city = parts[parts.size() - 3];
            
            String street = '';
            for (Integer i = 0; i < parts.size() - 3; i++) {
                street += (i > 0 ? ', ' : '') + parts[i];
            }
            addr.street = street;
            
            return addr;
        }
    }
    
    @TestVisible
    private static String normalizeCountry(String countryName) {
        if (String.isBlank(countryName)) return null;
        Map<String, String> countryMap = new Map<String, String>{
            'India' => 'IN',
            'United States' => 'US',
            'United Kingdom' => 'UK'
        };
        return countryMap.containsKey(countryName) ? countryMap.get(countryName) : countryName;
    }
    
    @TestVisible
    private static String normalizeState(String stateName) {
        if (String.isBlank(stateName)) return null;
        Map<String, String> stateMap = new Map<String, String>{
            'Andhra Pradesh' => 'AP',
            'Arunachal Pradesh' => 'AR',
            'Assam' => 'AS',
            'Bihar' => 'BR',
            'Chhattisgarh' => 'CG',
            'Goa' => 'GA',
            'Gujarat' => 'GJ',
            'Haryana' => 'HR',
            'Himachal Pradesh' => 'HP',
            'Jharkhand' => 'JH',
            'Karnataka' => 'KA',
            'Kerala' => 'KL',
            'Madhya Pradesh' => 'MP',
            'Maharashtra' => 'MH',
            'Manipur' => 'MN',
            'Meghalaya' => 'ML',
            'Mizoram' => 'MZ',
            'Nagaland' => 'NL',
            'Odisha' => 'OD',
            'Punjab' => 'PB',
            'Rajasthan' => 'RJ',
            'Sikkim' => 'SK',
            'Tamil Nadu' => 'TN',
            'Telangana' => 'TG',
            'Tripura' => 'TR',
            'Uttar Pradesh' => 'UP',
            'Uttarakhand' => 'UK',
            'West Bengal' => 'WB'
        };
        return stateMap.containsKey(stateName) ? stateMap.get(stateName) : stateName;
    }
    
    private static void setFarmerAddress(Farmer__c farmerRec, String fullAddress) {
        AddressParser parsed = new AddressParser().parse(fullAddress);
        
        farmerRec.Address__Street__s     = parsed.street;
        farmerRec.Address__City__s       = parsed.city;
        farmerRec.Address__StateCode__s  = normalizeState(parsed.state);
        farmerRec.Address__PostalCode__s = parsed.postalCode;
        farmerRec.Address__CountryCode__s= normalizeCountry(parsed.country);
    }
    
    private static void setPlotAddress(Farmer__c farmerRec, String fullAddress) {
        AddressParser parsed = new AddressParser().parse(fullAddress);
        
        farmerRec.Plot_Address__Street__s     = parsed.street;
        farmerRec.Plot_Address__City__s       = parsed.city;
        farmerRec.Plot_Address__StateCode__s  = normalizeState(parsed.state);
        farmerRec.Plot_Address__PostalCode__s = parsed.postalCode;
        farmerRec.Plot_Address__CountryCode__s= normalizeCountry(parsed.country);
    }
    
    @TestVisible
    private static void setPlotCoordinates(Farmer__c farmerRec, List<List<Double>> coords) {
        if (coords.isEmpty()) return;
        
        List<List<Double>> polygon = coords;
        
        for (Integer i = 0; i < Math.min(5, polygon.size()); i++) {
            List<Double> point = polygon[i];
            Double longitude = point[0];
            Double latitude  = point[1];
            
            if (i == 0) {
                farmerRec.Geo_Location_1__Latitude__s = latitude;
                farmerRec.Geo_Location_1__Longitude__s = longitude;
            }
            if (i == 1) {
                farmerRec.Geo_Location_2__Latitude__s = latitude;
                farmerRec.Geo_Location_2__Longitude__s = longitude;
            }
            if (i == 2) {
                farmerRec.Geo_Location_3__Latitude__s = latitude;
                farmerRec.Geo_Location_3__Longitude__s = longitude;
            }
            if (i == 3) {
                farmerRec.Geo_Location_4__Latitude__s = latitude;
                farmerRec.Geo_Location_4__Longitude__s = longitude;
            }
            if (i == 4) {
                farmerRec.Geo_Location_5__Latitude__s = latitude;
                farmerRec.Geo_Location_5__Longitude__s = longitude;
            }
        }
    }
    
    private static List<Id> upsertFarmers(List<SoilHealthWrapper> wrapperList, String source) {
        Set<String> externalIds = new Set<String>();
        for (SoilHealthWrapper w : wrapperList) {
            if (w.farmer != null && String.isNotBlank(w.farmer.id)) {
                externalIds.add(w.farmer.id);
            }
        }

        Map<String, Farmer__c> existingFarmers = new Map<String, Farmer__c>();
        for (Farmer__c existing : [SELECT Id, External_API_Id__c FROM Farmer__c WHERE External_API_Id__c IN :externalIds]) {
            existingFarmers.put(existing.External_API_Id__c, existing);
        }

        List<Farmer__c> farmersToUpsert = new List<Farmer__c>();

        for (SoilHealthWrapper w : wrapperList) {
            if (String.isBlank(w.farmer.id)) {
                throw new AuraException('Missing farmer.id in request payload');
            }
            
            Farmer__c farmerRec = existingFarmers.containsKey(w.farmer.id)? existingFarmers.get(w.farmer.id) : new Farmer__c();

            farmerRec.External_API_Id__c = w.farmer.id;
            farmerRec.Name = w.farmer.name;
            farmerRec.Mobile_Number__c = w.farmer.phone;
            setFarmerAddress(farmerRec, w.farmer.address);
            farmerRec.Source__c = source;
            
            if (w.plot != null) {
                farmerRec.Plot_Id__c = w.plot.id;
                farmerRec.Plot_Reference_Code__c = w.plot.plotReferenceCode;
                setPlotAddress(farmerRec, w.plot.address);
                farmerRec.Land_Size_Area_acre_ha__c = w.plot.area;
                farmerRec.Land_Size_UOM__c = w.plot.areaUnit;
                farmerRec.Soil_Type__c = w.plot.soilType;
                farmerRec.Survey_No__c = w.plot.surveyNo;
                if (w.plot.location != null && w.plot.location.coordinates != null) {
                    List<Object> rawCoords = (List<Object>) w.plot.location.coordinates;
                    List<List<Double>> coords = new List<List<Double>>();
        
                    for (Object outerList : rawCoords) {
                        List<Object> innerList = (List<Object>) outerList;
                        for (Object coordObj : innerList) {
                            List<Object> pair = (List<Object>) coordObj;
                            List<Double> converted = new List<Double>();
                            for (Object val : pair) {
                                if (val instanceof Decimal) {
                                    converted.add(((Decimal)val).doubleValue());
                                } else if (val instanceof Double) {
                                    converted.add((Double)val);
                                }
                            }
                            coords.add(converted);
                        }
                    }
        
                    setPlotCoordinates(farmerRec, coords);
                }
            }
            
            if (String.isNotBlank(farmerRec.External_API_Id__c)) {
                farmersToUpsert.add(farmerRec);
            }
        }

        upsert farmersToUpsert External_API_Id__c;
        
        List<Id> farmerIds = new List<Id>();
        for (Farmer__c f : farmersToUpsert) {
            farmerIds.add(f.Id);
        }
        return farmerIds;
    }
    
    private static List<Id> upsertSoilSample(List<SoilHealthWrapper> wrapperList, Id farmerId, String source) {
        System.debug('wrapperList ====>'+wrapperList+' farmerId===>'+farmerId);
        Set<String> testIds = new Set<String>();
        for (SoilHealthWrapper w : wrapperList) {
            if (w.testDetails != null && String.isNotBlank(w.testDetails.id)) {
                testIds.add(w.testDetails.id);
            }
        }

        Map<String, Soil_Sample__c> existingSamples = new Map<String, Soil_Sample__c>();
        if (!testIds.isEmpty()) {
         	for (Soil_Sample__c existing : [SELECT Id, Test_Id__c FROM Soil_Sample__c WHERE Test_Id__c IN :testIds]) {
                existingSamples.put(existing.Test_Id__c, existing);
            }   
        }

        List<Soil_Sample__c> soilSampleToUpsert = new List<Soil_Sample__c>();

        for (SoilHealthWrapper w : wrapperList) {
            System.debug('w=====>'+w);
            System.debug('w.testDetails'+w.testDetails);
            if (w.testDetails == null) continue;
            
            if (String.isBlank(w.testDetails.id)) {
                RestContext.response.statusCode = 400;
                RestContext.response.responseBody = Blob.valueOf('{"error":"Missing testDetails.id in request payload"}');
                return new List<Id>();
            }
            
            Soil_Sample__c soilSampleRec = existingSamples.containsKey(w.testDetails.id)? existingSamples.get(w.testDetails.id) : new Soil_Sample__c();
			
            soilSampleRec.Test_Id__c = w.testDetails.id;
            System.debug('w.testDetails.id=====>'+w.testDetails.id);
            soilSampleRec.External_API_Id__c = w.testDetails.externalId;
            soilSampleRec.QR_Code__c = w.testDetails.qrCode;  
            soilSampleRec.Crop__c = w.testDetails.crop;
            
            if (String.isBlank(w.testDetails.sampledAt)) {
                System.debug('Inside if =====================>');
                RestContext.response.statusCode = 400;
                RestContext.response.responseBody = Blob.valueOf('{"error":"Missing sampledAt in request payload"}');
                return new List<Id>();
            } else {
                try {
                    System.debug('w.testDetails.sampledAt===========>'+w.testDetails.sampledAt);
                    String rawDate = w.testDetails.sampledAt;
                    System.debug('rawDate => ' + rawDate);
                    
                    // Remove milliseconds and 'Z'
                    String cleaned = rawDate.replace('T', ' ').replace('Z', '');
                    if (cleaned.contains('.')) {
                        cleaned = cleaned.substring(0, cleaned.indexOf('.')); 
                    }
                    
                    System.debug('cleaned => ' + cleaned);
                    soilSampleRec.Sample_Collection_Date_Time__c = DateTime.valueOfGmt(cleaned);
                    System.debug('Parsed DateTime => ' + soilSampleRec.Sample_Collection_Date_Time__c);
                } catch (Exception e) {
                    System.debug('In catch block sampledAt======>');
                    RestContext.response.statusCode = 400;
                    RestContext.response.responseBody = Blob.valueOf('{"error":"Invalid date format for sampledAt"}');
                    sendExceptionEmail('Sample Collection Date: ' + e.getMessage(), RestContext.response.statusCode);
                    return new List<Id>();
                }
            }
            if (String.isNotBlank(w.testDetails.completedAt)) {
                try {
                    System.debug('w.testDetails.completedAt===========>'+w.testDetails.completedAt);
                    String rawDate = w.testDetails.completedAt;
                    System.debug('rawDate => ' + rawDate);
                    
                    // Remove milliseconds and 'Z'
                    String cleaned = rawDate.replace('T', ' ').replace('Z', '');
                    if (cleaned.contains('.')) {
                        cleaned = cleaned.substring(0, cleaned.indexOf('.')); 
                    }
                    
                    System.debug('cleaned => ' + cleaned);
                    soilSampleRec.Sample_Completion_Date_Time__c = DateTime.valueOfGmt(cleaned);
                    System.debug('Parsed DateTime => ' + soilSampleRec.Sample_Completion_Date_Time__c);
                } catch (Exception e) {
                    System.debug('In catch block completedAt======>');
                    RestContext.response.statusCode = 400;
                    RestContext.response.responseBody = Blob.valueOf('{"error":"Invalid date format for completedAt"}');
                    sendExceptionEmail('Sample Completion Date: ' + e.getMessage(), RestContext.response.statusCode);
                    return new List<Id>();
                }
            }
            
            if (w.testCentre != null) {
                soilSampleRec.Test_Centre_Id__c = w.testCentre.id;
                soilSampleRec.Test_Centre_Code__c = w.testCentre.code;
                soilSampleRec.Test_Centre_Name__c = w.testCentre.name;
                soilSampleRec.Test_Centre_Address__c = w.testCentre.address;
            }
            
            if (w.plot != null) {
                soilSampleRec.Land_Size_Area_acre_ha__c = w.plot.area;
                soilSampleRec.Land_Size_UOM__c = w.plot.areaUnit;
            }
            
            soilSampleRec.Farmer__c = farmerId;
            soilSampleRec.Source__c = source;
            
            /*if (soilSampleRec.OwnerId == null || String.isBlank(soilSampleRec.OwnerId)) {
                if (farmerId != null) {
                    Farmer__c farmer = [SELECT OwnerId FROM Farmer__c WHERE Id = :farmerId LIMIT 1];
                    soilSampleRec.OwnerId = farmer.OwnerId != null ? farmer.OwnerId : UserInfo.getUserId();
                } else {
                    soilSampleRec.OwnerId = UserInfo.getUserId();
                }
            }*/
            
            System.debug('soilSampleRec===============>'+soilSampleRec);
              
            soilSampleToUpsert.add(soilSampleRec);
        }
        
        System.debug('soilSampleToUpsert========================>'+soilSampleToUpsert);

        if (!soilSampleToUpsert.isEmpty()) {
            System.debug('Soil Samples to upsert====>' + soilSampleToUpsert.size() + ' ' + soilSampleToUpsert);
            upsert soilSampleToUpsert Test_Id__c;
        }
        
        Set<String> upsertedTestIds = new Set<String>();
        for (SoilHealthWrapper w : wrapperList) {
            if (w.testDetails != null && String.isNotBlank(w.testDetails.id)) {
                upsertedTestIds.add(w.testDetails.id);
            }
        }
    
        List<Id> soilSampleIds = new List<Id>();
        for (Soil_Sample__c s : [
            SELECT Id 
            FROM Soil_Sample__c 
            WHERE Test_Id__c IN :upsertedTestIds
        ]) {
            soilSampleIds.add(s.Id);
        }
        
        return soilSampleIds;
    }
    
    public static Id upsertSoilHealthCard(Id soilSampleId, SoilHealthWrapper.Results results, SoilHealthWrapper.Recommendations recommendations, SoilHealthWrapper.TestDetails testDetails, String source, Id farmerId) {
        // Query existing health card for the given soil sample
        List<Soil_Health_Card__c> existingCards = [SELECT Id, Name, Soil_Sample__c FROM Soil_Health_Card__c WHERE Soil_Sample__c = :soilSampleId LIMIT 1];
        Soil_Health_Card__c card;
        
        if (!existingCards.isEmpty()) {
            card = existingCards[0]; // update existing
        } else {
            card = new Soil_Health_Card__c(Soil_Sample__c = soilSampleId); // create new
        }
      
       	if (results.powerOfHydrogen != null) {
            card.Power_Of_Hydrogen_H__c = (results.powerOfHydrogen.value != null) ? Decimal.valueOf(results.powerOfHydrogen.value) : null;
            card.Hydrogen_UOM__c = results.powerOfHydrogen.unit;
        }
        if (results.nitrogen != null) {
            card.Available_Nitrogen_N__c = (results.nitrogen.value != null) ? Decimal.valueOf(results.nitrogen.value) : null;
            card.Nitrogen_UOM__c = results.nitrogen.unit;
        }
        if (results.phosphorus != null) {
            card.Availble_Phosphorous_P__c = (results.phosphorus.value != null) ? Decimal.valueOf(results.phosphorus.value) : null;
            card.Phosphorous_UOM__c = results.phosphorus.unit;
        }
        if (results.potassium != null) {
            card.Available_Potassium_K__c = (results.potassium.value != null) ? Decimal.valueOf(results.potassium.value) : null;
            card.Potassium_UOM__c = results.potassium.unit;
        }
        if (results.boron != null) {
            card.Available_Boron_mg_kg__c = (results.boron.value != null) ? Decimal.valueOf(results.boron.value) : null;
            card.Boron_UOM__c = results.boron.unit;
        }
        if (results.iron != null) {
            card.Available_Iron_mg_kg__c = (results.iron.value != null) ? String.valueOf(results.iron.value) : null;
            card.Iron_UOM__c = results.iron.unit;
        }
        if (results.sulphur != null) {
            card.Available_Sulphur_mg_kg__c = (results.sulphur.value != null) ? Decimal.valueOf(results.sulphur.value) : null;
            card.Sulphur_UOM__c = results.sulphur.unit;
        }
        if (results.copper != null) {
            card.Available_Copper_mg_kg__c = (results.copper.value != null) ? Decimal.valueOf(results.copper.value) : null;
            card.Copper_UOM__c = results.copper.unit;
        }
        if (results.zinc != null) {
            card.Available_Zinc_mg_kg__c = (results.zinc.value != null) ? Decimal.valueOf(results.zinc.value) : null;
            card.Zinc_UOM__c = results.zinc.unit;
        }
        if (results.electricalConductivity != null) {
            card.Electrical_Conductivity__c = (results.electricalConductivity.value != null) ? Decimal.valueOf(results.electricalConductivity.value) : null;
            card.Electrical_Conductivity_UOM__c = results.electricalConductivity.unit;
        }
        if (results.organicCarbon != null) {
            card.Organic_Carbon_SOC__c = (results.organicCarbon.value != null) ? Decimal.valueOf(results.organicCarbon.value) : null;
            card.Organic_Carbon_UOM__c = results.organicCarbon.unit;
        }
        if (results.organicMatter != null) {
            card.Organic_Matter__c = (results.organicMatter.value != null) ? Decimal.valueOf(results.organicMatter.value) : null;
            card.Organic_Matter_UOM__c = results.organicMatter.unit;
        }
        if (results.carbonStock != null) {
            card.Carbon_Stock_T_Ha__c = (results.carbonStock.value != null) ? Decimal.valueOf(results.carbonStock.value) : null;
            card.Carbon_Stock_UOM__c = results.carbonStock.unit;
        }
        if (results.bulkDensity != null) {
            card.Calculated_Bulk_Density__c = (results.bulkDensity.value != null) ? Decimal.valueOf(results.bulkDensity.value) : null;
            card.Bulk_Density_UOM__c = results.bulkDensity.unit;
        }
        if (results.manganese != null) {
            card.Available_Manganese_mg_kg__c = (results.manganese.value != null) ? Decimal.valueOf(results.manganese.value) : null;
            card.Manganese_UOM__c = results.manganese.unit;
        }
        if (results.soilHealthIndex != null) {
            card.Soil_Health_Index__c = (results.soilHealthIndex.value != null) ? Decimal.valueOf(results.soilHealthIndex.value) : null;
            card.Soil_Health_Index_UOM__c = results.soilHealthIndex.unit;
        }
        if (results.soilDepth != null) {
            card.Soil_Depth__c = (results.soilDepth.value != null) ? Decimal.valueOf(results.soilDepth.value) : null;
            card.Soil_Depth_UOM__c = results.soilDepth.unit;
        }
        
        if (recommendations != null && recommendations.combination1 != null) {
            for (SoilHealthWrapper.Combination comb : recommendations.combination1) {
                if (comb.name == 'DAP') {
                    card.DAP__c = (comb.quantity != null) ? String.valueOf(comb.quantity) : null;
                    card.DAP_UOM__c = comb.unit;
                }
                if (comb.name == 'MOP') {
                    card.MOP_1__c = (comb.quantity != null) ? String.valueOf(comb.quantity) : null;
                    card.MOP_1_UOM__c = comb.unit;
                }
                if (comb.name == 'Urea') {
                    card.Urea_1__c = (comb.quantity != null) ? String.valueOf(comb.quantity) : null;
                    card.Urea_1_UOM__c = comb.unit;
                }
            }
        }
        
        if (recommendations != null && recommendations.combination2 != null) {
            for (SoilHealthWrapper.Combination comb : recommendations.combination2) {
                if (comb.name == 'SSP') {
                    card.SSP__c = (comb.quantity != null) ? String.valueOf(comb.quantity) : null;
                    card.SSP_UOM__c = comb.unit;
                }
                if (comb.name == 'MOP') {
                    card.MOP_2__c = (comb.quantity != null) ? String.valueOf(comb.quantity) : null;
                    card.MOP_2_UOM__c = comb.unit;
                }
                if (comb.name == 'Urea') {
                    card.Urea_2__c = (comb.quantity != null) ? String.valueOf(comb.quantity) : null;
                    card.Urea_2_UOM__c = comb.unit;
                }
            }
        }

        if (recommendations != null && recommendations.combination3 != null) {
            for (SoilHealthWrapper.Combination comb : recommendations.combination3) {
                if (comb.name == 'TSP') {
                    card.TSP__c = (comb.quantity != null) ? String.valueOf(comb.quantity) : null;
                    card.TSP_UOM__c = comb.unit;
                }
                if (comb.name == 'MOP') {
                    card.MOP_3__c = (comb.quantity != null) ? String.valueOf(comb.quantity) : null;
                    card.MOP_3_UOM__c = comb.unit;
                }
                if (comb.name == 'Urea') {
                    card.Urea_3__c = (comb.quantity != null) ? String.valueOf(comb.quantity) : null;
                    card.Urea_3_UOM__c = comb.unit;
                }
            }
        }
        
        if (recommendations != null && recommendations.micronutrient != null) {
            for (SoilHealthWrapper.Micronutrient comb : recommendations.micronutrient) {
                 card.Micronutrient_Name__c = comb.name;
                 card.Micronutrient_Quantity__c = (comb.quantity != null) ? Decimal.valueOf(comb.quantity) : null;
                 card.Micronutrient_UOM__c = comb.unit;
            }
        }
        
        if (recommendations != null && recommendations.soilConditioner != null) {
            for (SoilHealthWrapper.SoilConditioner comb : recommendations.soilConditioner) {
                 card.Soil_Conditioner_Name__c = comb.name;
                 card.Soil_Conditioner_Quantity__c = (comb.quantity != null) ? Decimal.valueOf(comb.quantity) : null;
                 card.Soil_Conditioner_UOM__c = comb.unit;
            }
        }
        
		if (recommendations != null && recommendations.reclamation != null) {
            for (SoilHealthWrapper.Reclamation comb : recommendations.reclamation) {
                 card.Reclamation_Name__c = comb.name;
                 card.Reclamation_Quantity__c = (comb.value != null) ? Decimal.valueOf(comb.value) : null;
                 card.Reclamation_UOM__c = comb.unit;
            }
        }
        
        card.Recommendation_Source__c = testDetails.recommendationSource;
        card.Source__c = source;
        card.Soil_Sample__c = soilSampleId;
        card.Farmer_Name__c = farmerId;
        
        if (card.Id != null) {
            update card;
        } else {
            insert card;
        }
        
        return card.Id;
    }
    
    private static void sendExceptionEmail(String errorMessage,Integer statusCode) {
        try {
            String emailStr = System.Label.Exception_Info_Emails;
            List<String> emailList = new List<String>();
            for(String emailAddress : emailStr.split(',')){
                emailList.add(emailAddress.trim());
            }
            System.debug('emailList======>'+emailList);
    		
            OrgWideEmailAddress owea = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE DisplayName = 'No Reply' LIMIT 1];
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setOrgWideEmailAddressId(owea.Id);
            mail.setToAddresses(emailList);
            mail.setSubject('SoilHealthCardUpdation Exception Notification');
            String body = 'Dear User,\n\n' +
                      	  'An exception occurred in SoilHealthCardUpdation class.\n\n' +
                		  'Status Code: ' + statusCode + '\n' +
                      	  'Error: ' + errorMessage + '\n\n' +
                          'OCP Pvt Ltd.';
            mail.setPlainTextBody(body);
    
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        } catch (Exception ex) {
            System.debug('Failed to send exception email: ' + ex.getMessage());
        }
    }
}