public with sharing class AccountCreationTable_Controller {
    @AuraEnabled
    public static void createAccountRecords(List<Map<String, String>> accounts, Id visitId) {
        System.debug('visit id===========>'+ visitId);
       

        List<Account> accountList = new List<Account>();
        for (Map<String, String> row : accounts) {
            Account acc = new Account(
                Name = row.get('name'),
                Phone = row.get('phone'),
                District__c = row.get('district'),
                Farmer_s_Average_Landholding_area__c = row.get('landholding'),
                Market__c = row.get('market'),
                No_Of_Retailers_Connect__c = (row.get('retailers') != null) ? String.valueOf(row.get('retailers')) : null,
                Visit__c = visitId,
                BillingCountry = 'India',
                BillingCountryCode = 'IN',
                BillingStreet = row.get('billingStreet'),
                BillingPostalCode = row.get('postalCode'),
                BillingStateCode = row.get('state'),
                City__c = row.get('city')
            );
         
            System.debug(
            'Name=' + row.get('name') +
            ', Phone=' + row.get('phone') +
            ', District=' + row.get('district') +
            ', Landholding=' + row.get('landholding') +
            ', Retailers=' + row.get('retailers') +
            ', Street=' + row.get('billingStreet') +
            ', PostalCode=' + row.get('postalCode') +
            ', State=' + row.get('state') +
            ', City=' + row.get('city')
        );

           accountList.add(acc);
        }
        insert accountList;
    }
}