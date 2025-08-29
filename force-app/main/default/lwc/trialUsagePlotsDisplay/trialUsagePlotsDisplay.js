import { LightningElement, api, wire, track } from 'lwc';
import getTrialUsagesByTrialId from '@salesforce/apex/TrialUsageDisplay_Controller.getAllPlotTreatments';

export default class TrialUsageDisplay extends LightningElement {
    @api recordId; 
    @track trialUsages;
    @track isLoading = true;

    connectedCallback() {
        console.log('connectedCallback - recordId:', this.recordId);
    }

    renderedCallback() {
        console.log('renderedCallback - recordId:', this.recordId);
    }

    

    @wire(getTrialUsagesByTrialId, { trialId: '$recordId' })
    wiredData({ error, data }) {
        console.log('Wired method triggered');
        console.log('recordId in wire:', this.recordId);

        this.isLoading = false;

        if (data) {
            console.log('Trial Usages data received:', JSON.stringify(data));
            this.trialUsages = data;
        } else if (error) {
            console.error('Error loading Trial Usages:', JSON.stringify(error));
        } else {
            console.warn('Wire executed but no data or error returned.');
        }
    }
}