@isTest
public class SplitchoiceTest {

    @isTest
    static void testMultipleChoices() {
        Splitchoice.ChoiceInput input = new Splitchoice.ChoiceInput();
        input.choiceLabels = 'Apple;Banana;Mango';

        List<Splitchoice.ChoiceItem> results = Splitchoice.split(
            new List<Splitchoice.ChoiceInput>{ input }
        );

        System.assertEquals(3, results.size(), 'Should return 3 items');
        System.assertEquals('Apple', results[0].label);
        System.assertEquals('Banana', results[1].label);
        System.assertEquals('Mango', results[2].label);
    }

    @isTest
    static void testSingleChoice() {
        Splitchoice.ChoiceInput input = new Splitchoice.ChoiceInput();
        input.choiceLabels = 'Orange';

        List<Splitchoice.ChoiceItem> results = Splitchoice.split(
            new List<Splitchoice.ChoiceInput>{ input }
        );

        System.assertEquals(1, results.size(), 'Should return 1 item');
        System.assertEquals('Orange', results[0].label);
    }

    @isTest
    static void testEmptyChoiceString() {
        Splitchoice.ChoiceInput input = new Splitchoice.ChoiceInput();
        input.choiceLabels = '';

        List<Splitchoice.ChoiceItem> results = Splitchoice.split(
            new List<Splitchoice.ChoiceInput>{ input }
        );

        System.assertEquals(1, results.size(), 'Empty string still results in 1 item');
        System.assertEquals('', results[0].label, 'Label should be empty string');
    }
}