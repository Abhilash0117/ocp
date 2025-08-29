@isTest
public class MasterDataTestClass_Test {
	@isTest
    public static Id farmerFarmlandCreation(){
         Farmer__c farmer = new Farmer__c(Name = 'Test farmer',District__c = 'test village',City__c='Pune',
                                       Address__Street__s='test street',Address__PostalCode__s='56565',Address__StateCode__s='KA',Address__CountryCode__s='IN');
        insert farmer;
        Farmlands__c farmland = new Farmlands__c(Farmer__c = farmer.Id,District__c
        
        
        
        
        ='Test district',Land_Size_Area_acre_ha__c=8,
                                Land_Size_UOM__c='Kg/ha',City__c='Pune',Address__Street__s='test street',Address__PostalCode__s='56565',Address__StateCode__s='KA',Address__CountryCode__s='IN');
        insert farmland;
        return farmland.Id;
       

    }
    
    @isTest
    public static Id trialTUCreation(){
         Trial__c trial = new Trial__c(
        Farmland__c = MasterDataTestClass_Test.farmerFarmlandCreation(),
        Start_Date__c = Date.newInstance(2020,3,20),
        Crop__c = 'Soybean',
        Land_Size__c = 9,
        Land_Size_UOM__c = 'Kg/acre'
        );
        insert trial;
        

        Trial_Usage__c trialUsage = new Trial_Usage__c(
            
            Trial__c = trial.Id,
            Plot_1_Product_Used__c = 'DAP;TSP',
            Plot_2_Product_Used__c = 'DAP;TSP',
            Parameters__c = 'Ca/K Ratio;Mg/K Ratio',
            Moment_Of_Application__c = 'Flowering'
        );
        insert trialUsage;
        return trialUsage.Id;

    }
     static User createTestUser() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User u = new User(
            Alias = 'tuser',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'Asia/Kolkata',
            UserName = 'testuser' + DateTime.now().getTime() + '@example.com'
        );
        insert u;
        return u;
    }

    static void setupDayVisitPlan(Id userId) {
        Day_Visit_Plan__c plan = new Day_Visit_Plan__c(
            User__c = userId,
            Check_In_Date_Time__c = System.now().addHours(-1)
        );
        insert plan;
    }
    

}