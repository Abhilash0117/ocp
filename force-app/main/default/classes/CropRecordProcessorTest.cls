/**
* Author: Indu C R
*/

@IsTest
private class CropRecordProcessorTest {

    @IsTest
    static void testExecute_SingleBatch() {
        List<CropAPIWrapper.CropRecord> recs = new List<CropAPIWrapper.CropRecord>();
        CropAPIWrapper.CropRecord r1 = new CropAPIWrapper.CropRecord();
        r1.state = 'Karnataka';
        r1.district = 'Bangalore';
        r1.market = 'Local Market';
        r1.commodity = 'Wheat';
        r1.variety = 'Durum';
        r1.grade = 'A';
        r1.arrival_date = Date.today().format();
        r1.min_price = '100';
        r1.max_price = '200';
        r1.modal_price = '150';
        recs.add(r1);

        CropAPIWrapper.CropRecord r2 = new CropAPIWrapper.CropRecord();
        r2.commodity = '';
        recs.add(r2);

        CropAPIWrapper.CropRecord r3 = new CropAPIWrapper.CropRecord();
        r3.commodity = 'Rice';
        r3.arrival_date = 'bad-date';
        r3.min_price = 'xyz';
        r3.max_price = '500';
        r3.modal_price = '';
        recs.add(r3);

        Test.startTest();
        System.enqueueJob(new CropRecordProcessor(recs, 0));
        Test.stopTest();
    }
}