public class Splitchoice {
  
    @InvocableMethod(label='Split Choices')
    public static List<ChoiceItem> split(List<ChoiceInput> inputs) {
        List<ChoiceItem> results = new List<ChoiceItem>();
        for (ChoiceInput input : inputs) {
            List<String> labels = input.choiceLabels.split(';');
            for (String label : labels) {
                results.add(new ChoiceItem(label));
            }
        }
        return results;
    }

    public class ChoiceInput {
        @InvocableVariable
        public String choiceLabels;
    }

    public class ChoiceItem {
        @InvocableVariable
        public String label;

        public ChoiceItem(String label) {
            this.label = label;
        }
    }



}