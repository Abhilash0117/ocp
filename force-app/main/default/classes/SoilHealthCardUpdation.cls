/**
* Author: Indu C R
*/

@RestResource(urlMapping='/sendLeadSourceDetails')
global without sharing class SoilHealthCardUpdation {
	
    @httpPost
    global static void doPost(){
        RestRequest request = RestContext.request;
        Blob body = request.requestBody;
        String requestString = body.toString();
        
        SoilHealthWrapper wrapper = (SoilHealthWrapper) JSON.deserialize(requestString, SoilHealthWrapper.class);
        
        if (wrapper == null) {
            RestContext.response.statusCode = 400;
            RestContext.response.responseBody = Blob.valueOf('{"error":"Request body does not match expected structure"}');
            return;
        }
      
        // Farmer
        List<Id> farmerIds = upsertFarmers(new List<SoilHealthWrapper>{wrapper}, wrapper.source);
        Id farmerId = !farmerIds.isEmpty() ? farmerIds[0] : null;
        
        // Soil Sample
        List<Id> soilSampleIds = upsertSoilSample(new List<SoilHealthWrapper>{wrapper}, farmerId);
        Id soilSampleId = !soilSampleIds.isEmpty() ? soilSampleIds[0] : null;
        
        // Soil Health Card
        upsertSoilHealthCard(soilSampleId, wrapper.testDetails.results, wrapper.testDetails.recommendations, wrapper.testDetails, wrapper.source, farmerId);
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
    
    private static void setFarmerAddress(Farmer__c farmerRec, String fullAddress) {
        AddressParser parsed = new AddressParser().parse(fullAddress);
        
        farmerRec.Address__Street__s     = parsed.street;
        farmerRec.Address__City__s       = parsed.city;
        farmerRec.Address__StateCode__s  = parsed.state;
        farmerRec.Address__PostalCode__s = parsed.postalCode;
        farmerRec.Address__CountryCode__s= parsed.country;
    }
    
    private static void setPlotAddress(Farmer__c farmerRec, String fullAddress) {
        AddressParser parsed = new AddressParser().parse(fullAddress);
        
        farmerRec.Plot_Address__Street__s     = parsed.street;
        farmerRec.Plot_Address__City__s       = parsed.city;
        farmerRec.Plot_Address__StateCode__s  = parsed.state;
        farmerRec.Plot_Address__PostalCode__s = parsed.postalCode;
        farmerRec.Plot_Address__CountryCode__s= parsed.country;
    }
    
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

        Map<Id, Farmer__c> existingFarmers = new Map<Id, Farmer__c>();
        for (Farmer__c existing : [SELECT External_API_Id__c FROM Farmer__c WHERE Id IN :externalIds]) {
            existingFarmers.put(existing.Id, existing);
        }

        List<Farmer__c> farmersToUpsert = new List<Farmer__c>();

        for (SoilHealthWrapper w : wrapperList) {
            Farmer__c farmerRec = existingFarmers.containsKey(w.farmer.id)? existingFarmers.get(w.farmer.id) : new Farmer__c();

            //farmerRec.External_API_Id__c = w.farmer.id;
            farmerRec.Name = w.farmer.name;
            farmerRec.Mobile_Number__c = w.farmer.phone;
            setFarmerAddress(farmerRec, w.farmer.address);
            farmerRec.Source__c = source;
            
            if (w.plot != null) {
                farmerRec.Plot_Id__c = w.plot.id;
                farmerRec.Plot_Reference_Code__c = w.plot.plotReferenceCode;
                setPlotAddress(farmerRec, w.plot.address);
                farmerRec.Land_Size_Area_acre_ha__c = w.plot.area;
                farmerRec.Soil_Type__c = w.plot.soilType;
                farmerRec.Survey_No__c = w.plot.surveyNo;
                if (w.plot.location != null && w.plot.location.coordinates != null) {
                    List<Object> rawCoords = (List<Object>) w.plot.location.coordinates;
                    List<List<Double>> coords = new List<List<Double>>();
        
                    for (Object coordObj : rawCoords) {
                        List<Object> innerList = (List<Object>) coordObj;
                        List<Double> converted = new List<Double>();
                        for (Object val : innerList) {
                            converted.add((Double)val);
                        }
                        coords.add(converted);
                    }
        
                    setPlotCoordinates(farmerRec, coords);
                }
            }
            
            farmersToUpsert.add(farmerRec);
        }

        upsert farmersToUpsert;
        
        List<Id> farmerIds = new List<Id>();
        for (Farmer__c f : farmersToUpsert) {
            farmerIds.add(f.Id);
        }
        return farmerIds;
    }
    
    private static List<Id> upsertSoilSample(List<SoilHealthWrapper> wrapperList, Id farmerId) {
        Set<String> externalIds = new Set<String>();
        for (SoilHealthWrapper w : wrapperList) {
            if (w.testDetails != null && String.isNotBlank(w.testDetails.id)) {
                externalIds.add(w.testDetails.id);
            }
        }

        Map<Id, Soil_Sample__c> existingSamples = new Map<Id, Soil_Sample__c>();
        for (Soil_Sample__c existing : [SELECT External_API_Id__c FROM Soil_Sample__c WHERE Id IN :externalIds]) {
            existingSamples.put(existing.Id, existing);
        }

        List<Soil_Sample__c> soilSampleToUpsert = new List<Soil_Sample__c>();

        for (SoilHealthWrapper w : wrapperList) {
            if (w.testDetails == null) continue;
            Soil_Sample__c soilSampleRec = existingSamples.containsKey(w.testDetails.id)? existingSamples.get(w.testDetails.id) : new Soil_Sample__c();

            soilSampleRec.Test_Id__c = w.testDetails.id;
            //soilSampleRec.External_API_Id__c = w.testDetails.externalId;
            soilSampleRec.QR_Code__c = w.testDetails.qrCode;
            soilSampleRec.Sample_Collection_Date_Time__c = w.testDetails.sampledAt;
            soilSampleRec.Sample_Completion_Date_Time__c = w.testDetails.completedAt;
            
            if (w.testCentre != null) {
                soilSampleRec.Test_Centre_Id__c = w.testCentre.id;
                soilSampleRec.Test_Centre_Name__c = w.testCentre.name;
                soilSampleRec.Test_Centre_Address__c = w.testCentre.address;
            }
            
            soilSampleRec.Farmer__c = farmerId;
              
            soilSampleToUpsert.add(soilSampleRec);
        }

        upsert soilSampleToUpsert;
        
        List<Id> soilSampleIds = new List<Id>();
        for (Soil_Sample__c f : soilSampleToUpsert) {
            soilSampleIds.add(f.Id);
        }
        return soilSampleIds;
    }
    
    public static void upsertSoilHealthCard(Id soilSampleId, SoilHealthWrapper.Results results, SoilHealthWrapper.Recommendations recommendations, SoilHealthWrapper.TestDetails testDetails, String source, Id farmerId) {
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
            card.Available_Iron_mg_kg__c = (results.iron.value != null) ? Decimal.valueOf(results.iron.value) : null;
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
            card.Carbon_Stock_UOM__c = results.organicCarbon.unit;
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
    }
}