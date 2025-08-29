import { LightningElement, track, wire,api } from 'lwc';
import getPlotTreatmentData from '@salesforce/apex/PlotsDisplay_Controller.getAllPlotTreatments';

export default class PlotsDisplay extends LightningElement {
    @track plotSections;
    @api recordId;

   @wire(getPlotTreatmentData, { trialUsageId: '$recordId' })
wiredPlotData({ error, data }) {
    if (data) {
        console.log('Fetched data: ', JSON.stringify(data));
        this.plotSections = data;
    } else if (error) {
        console.error('Error while fetching data', error);
    }
}


}