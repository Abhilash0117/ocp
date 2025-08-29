public with sharing class WeatherService { 

    @InvocableMethod(label='Join Text Collection with Line Breaks')
    public static List<String> joinText(List<List<String>> inputCollections) {
        List<String> results = new List<String>();
        for (List<String> col : inputCollections) {
          
            results.add(String.join(col, '\n'));
        }
        return results;
    }
}