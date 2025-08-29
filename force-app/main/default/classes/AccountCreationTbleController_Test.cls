@isTest
public class AccountCreationTbleController_Test {
    @isTest
    static void testCreateAccountRecords() {
        Day_Visit_Plan__c dvp = new Day_Visit_Plan__c(Check_Out_By__c = 'System');
        insert dvp;

        Visit__c visit = new Visit__c(Punch_Out_By__c = 'System', Day_Visit_Plan__c = dvp.Id);
        insert visit;

        List<Map<String, String>> testAccounts = new List<Map<String, String>>();
        Map<String, String> row = new Map<String, String>{
            'name' => 'Test Account',
            'phone' => '9999999999',
            'district' => 'Test District',
            'landholding' => '0-1.00 ha : Marginal Farmers',
            'market' => 'Test Market',
            'retailers' => '5',
            'billingStreet' => '123 Main St',
            'postalCode' => '123456',
            'state' => 'Karnataka',
            'city' => 'Pune'
        };
        testAccounts.add(row);

        Test.startTest();
        AccountCreationTable_Controller.createAccountRecords(testAccounts, visit.Id);
        Test.stopTest();

        List<Account> createdAccounts = [SELECT Id, Name, Visit__c FROM Account WHERE Visit__c = :visit.Id];
        System.assertEquals(1, createdAccounts.size(), 'Account should be created');
        System.assertEquals('Test Account', createdAccounts[0].Name);
    }
}