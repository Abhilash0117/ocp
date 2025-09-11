/**
* Author: Indu C R
*/

@IsTest
private class FertilizerUsageWrapperTest {

    @IsTest
    static void testWrapperConstructor() {
        // Create dummy Fertilizer record
        Fertilizer__c fert = new Fertilizer__c(
            Name = 'Test Fertilizer',
            Type__c = 'Nitrogen'
        );

        // Create dummy Fertilizer Usage record
        Fertilizer_Usage__c usage = new Fertilizer_Usage__c();

        // Call the wrapper constructor
        FertilizerUsageWrapper wrapper = new FertilizerUsageWrapper(fert, usage);
    }
}