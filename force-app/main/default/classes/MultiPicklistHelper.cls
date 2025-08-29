public with sharing class MultiPicklistHelper { 
    
    public class OutputWrapper { 
        @InvocableVariable public String value; 

   public OutputWrapper(String value) { 
        this.value = value; 
    } 
} 
 
@InvocableMethod(label='Get Multi-Picklist Values') 
public static List<OutputWrapper> getMultiPicklistValues(List<Id> ids) { 
   
     List<OutputWrapper> res = new List<OutputWrapper>(); 
 
    if (ids == null || ids.isEmpty()) { 
        return res; 
    } 
 
    try { 
        // Assuming you're only handling the first ID 
        Farmlands__c farmland = [ 
            SELECT Crop_Grown_During_Kharif1__c 
            FROM Farmlands__c 
            WHERE Id = :ids[0] 
            LIMIT 1 
        ]; 
 
        if (farmland.Crop_Grown_During_Kharif1__c != null) { 
            for (String val : farmland.Crop_Grown_During_Kharif1__c.split(';')) { 
                system.debug(val); 
                res.add(new OutputWrapper(val.trim())); 
            } 
        } 
 
    } catch (Exception e) { 
        System.debug('Error in MultiPicklistHelper: ' + e.getMessage()); 
    } 
     
    return res; 
} 
  

}