import { LightningElement, api, wire, track } from 'lwc';
import getTrialUsagesByTrialId from '@salesforce/apex/TrialUsageDisplay_Controller.getAllPlotTreatments';
import { refreshApex } from '@salesforce/apex';

export default class TrialUsageDisplay extends LightningElement {
    @api recordId; 
    @track trialUsages;
    @track isLoading = true;

    wiredResult;

    connectedCallback() {
        console.log('connectedCallback - recordId:', this.recordId);
        this.startAutoRefresh();
    }

    renderedCallback() {
        console.log('renderedCallback - recordId:', this.recordId);
    }

    @wire(getTrialUsagesByTrialId, { trialId: '$recordId' })
    wiredData(result) {
        console.log('Wired method triggered');
        console.log('recordId in wire:', this.recordId);

        this.wiredResult = result; 
        this.isLoading = false;

        if (result.data) {
            console.log('Trial Usages data received:', JSON.stringify(result.data));

            // 🔹 Preprocess data here to flatten relationships
            this.trialUsages = result.data.map(trial => {
                return {
                    ...trial,
                    fertilizerApplications: (trial.fertilizerApplications || []).map(f => ({
                        ...f,
                        plotName: f.Plot_Treatment__r ? f.Plot_Treatment__r.Name : '',
                        fertilizerName: f.Fertilizer__r ? f.Fertilizer__r.Name : '',
                        fertilizerType: f.Fertilizer__r ? f.Fertilizer__r.Type__c : ''
                    })),
                    parameterApplications: (trial.parameterApplications || []).map(p => ({
                        ...p,
                        plotName: p.Plot_Treatment__r ? p.Plot_Treatment__r.Name : '',
                        parameterName: p.Parameter__r ? p.Parameter__r.Name : ''
                    }))
                };
            });

        } else if (result.error) {
            console.error('Error loading Trial Usages:', JSON.stringify(result.error));
        } else {
            console.warn('Wire executed but no data or error returned.');
        }
    }

    startAutoRefresh() {
        setInterval(() => {
            console.log('Refreshing trial usages...');
            if (this.wiredResult) {
                refreshApex(this.wiredResult);
            }
        }, 1000);
    }
}