/**
* Author: Indu C R
*/

@IsTest
private class WeatherServiceTest {

    @IsTest
    static void testJoinText_withValidInput() {
        // Prepare test input
        List<List<String>> inputCollections = new List<List<String>>();
        inputCollections.add(new List<String>{'Sunny', 'Cloudy', 'Rainy'});
        inputCollections.add(new List<String>{'Hot', 'Warm', 'Cold'});

        // Call the method
        List<String> results = WeatherService.joinText(inputCollections);

        // Verify results
        System.assertEquals(2, results.size(), 'Should return 2 joined strings');
        System.assertEquals('Sunny\nCloudy\nRainy', results[0], 'First collection should be joined with line breaks');
        System.assertEquals('Hot\nWarm\nCold', results[1], 'Second collection should be joined with line breaks');
    }

    @IsTest
    static void testJoinText_withEmptyInnerList() {
        // Prepare input with an empty list
        List<List<String>> inputCollections = new List<List<String>>();
        inputCollections.add(new List<String>()); // empty inner list

        // Call the method
        List<String> results = WeatherService.joinText(inputCollections);

        // Verify result - should contain one empty string
        System.assertEquals(1, results.size(), 'Should return one result');
        System.assertEquals('', results[0], 'Empty list should result in empty string');
    }

    @IsTest
    static void testJoinText_withEmptyOuterList() {
        // Prepare completely empty input
        List<List<String>> inputCollections = new List<List<String>>();

        // Call the method
        List<String> results = WeatherService.joinText(inputCollections);

        // Verify result - should be empty
        System.assertEquals(0, results.size(), 'Empty input should return empty result');
    }
}