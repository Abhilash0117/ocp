/**
* Author: Indu C R
*/

public class SoilHealthWrapper {
	public String source; // Farmer, Soil Sample, Soil Health Card
    public TestDetails testDetails;
    public Farmer farmer;
    public Plot plot;
    public TestCentre testCentre;

    // Soil Sample
    public class TestDetails {
        public String id;
        public String externalId;
        public String qrCode;
        public String sampledAt;
        public String completedAt;
        public String crop;
        public Results results;
        public Recommendations recommendations;
        public String recommendationSource;
    }

    // SHC
    public class Results {
        public ResultValue powerOfHydrogen;
        public ResultValue nitrogen;
        public ResultValue phosphorus;
        public ResultValue potassium;
        public ResultValue boron;
        public ResultValue iron;
        public ResultValue sulphur;
        public ResultValue copper;
        public ResultValue zinc;
        public ResultValue electricalConductivity;
        public ResultValue organicCarbon;
        public ResultValue organicMatter;
        public ResultValue carbonStock;
        public ResultValue bulkDensity;
        public ResultValue manganese;
        public ResultValue soilHealthIndex;
        public ResultValue soilDepth;
    }
    
    public class ResultValue {
        public String value;
        public String unit;
    }

    //SHC
    public class Recommendations {
        public List<Combination> combination1;
        public List<Combination> combination2;
        public List<Combination> combination3;
        public List<Micronutrient> micronutrient;
        public List<SoilConditioner> soilConditioner;
        public List<Reclamation> reclamation;
    }

    public class Combination {
        public String name;
        public String quantity;
        public String unit;
    }
            
    public class Micronutrient {
        public String name;
        public String quantity;
        public String unit;
    }
            
    public class SoilConditioner {
        public String name;
        public String quantity;
        public String unit;
    }

    public class Reclamation {
        public String name;
        public String value;
        public String unit;
    }

    // Farmer
    public class Farmer {
        public String id;
        public String name;
        public String phone;
        public String address;
    }

    // Farmland
    public class Plot {
        public String id;
        public String plotReferenceCode;
        public String address;
        public Integer area;
        public String areaUnit;
        public String soilType;
        public String surveyNo;
        public Location location;
    }
    
    public class Location {
        public String type;
        public List<List<List<Decimal>>> coordinates; //Data type is Geolocation
    }

    // Soil Sample
    public class TestCentre {
        public String id;
        public String code;
        public String name;
        public String address;
    }
    
    public static SoilHealthWrapper parse(String json){
        return (SoilHealthWrapper) System.JSON.deserialize(json, SoilHealthWrapper.class);
    }
}