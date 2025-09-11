@isTest
public class BatchSendDailySummaryTest {
    
    static User createHeadUser() {
        Profile headProfile = [SELECT Id FROM Profile WHERE Name = 'Agronomist Head' LIMIT 1];
        UserRole headRole = new UserRole(Name = 'Agronomist Head Role');
        insert headRole;

        User headUser = new User(
            FirstName = 'Head',
            LastName = 'User',
            Email = 'head@test.com',
            Username = 'headuser' + DateTime.now().getTime() + '@test.com',
            Alias = 'huser',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = headProfile.Id,
            UserRoleId = headRole.Id
        );
        insert headUser;
        return headUser;
    }

    static User createAgUser(Id headId) {
        Profile agProfile = [SELECT Id FROM Profile WHERE Name = 'Agronomist' LIMIT 1];
        UserRole agRole = new UserRole(Name = 'Agronomist');
        insert agRole;

        User agUser = new User(
            FirstName = 'Agro',
            LastName = 'User',
            Email = 'agro@test.com',
            Username = 'agrouser' + DateTime.now().getTime() + '@test.com',
            Alias = 'auser',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = agProfile.Id,
            UserRoleId = agRole.Id,
            ManagerId = headId
        );
        insert agUser;
        return agUser;
    }

    static void setupData() {
        User headUser = createHeadUser();
        User agUser = createAgUser(headUser.Id);

        // Use runAs to avoid mixed DML
        System.runAs(agUser) {
            // Create Farmer__c
            Farmer__c farmer = new Farmer__c(
                Name = 'Test Farmer',
                OwnerId = agUser.Id,
                Mobile_Number__c = '1234567890',
                Email__c = 'farmer@test.com',
                //No_Of_Farmland__c = 5,
                Source__c = 'KRISHITANTRA',
                Address__City__s = 'Test City',
                Address__StateCode__s = 'KA'
            );
            insert farmer;
            
            // Day Visit Plan
            Day_Visit_Plan__c dvp = new Day_Visit_Plan__c(
            OwnerId = UserInfo.getUserId(),
            Check_In_Date_Time__c = System.now()    
            );
            insert dvp;

            // Create Retailer Account
            Account acc = new Account(
                Name = 'Test Retailer',
                OwnerId = agUser.Id,
                Phone = '9876543210',
                BillingCity = 'Pune',
                BillingState = 'Maharashtra',
                BillingCountry = 'India'
            );
            insert acc;
        }
    }

    @isTest
    static void testBatchSummary() {
        setupData();

        Test.startTest();
       // BatchSendDailySummary batch = new BatchSendDailySummary();
       // Database.executeBatch(batch, 1);
        
        Database.executeBatch(new BatchSendDailySummary(), 200);
        Test.stopTest();
    }
}