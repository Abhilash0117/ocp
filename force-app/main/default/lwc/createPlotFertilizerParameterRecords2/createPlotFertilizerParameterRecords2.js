import { LightningElement, api, wire, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import { NavigationMixin } from 'lightning/navigation';

import FERTILIZER_USAGE_OBJECT from '@salesforce/schema/Plot_Fertilizer_Application__c';
import APP_UOM_FIELD from '@salesforce/schema/Plot_Fertilizer_Application__c.Application_UOM__c';
import MRP_UOM_FIELD from '@salesforce/schema/Plot_Fertilizer_Application__c.MRP_UOM__c';

import getTrialPlotData from '@salesforce/apex/PlotFertilizerParameterRecords_contrlr2.getTrialPlotData';
import saveFertilizerApplications from '@salesforce/apex/PlotFertilizerParameterRecords_contrlr2.saveFertilizerApplications';
import saveParameterApplications from '@salesforce/apex/PlotFertilizerParameterRecords_contrlr2.saveParameterApplications';
import createTrialUsage from '@salesforce/apex/PlotFertilizerParameterRecords_contrlr2.createTrialUsage';
export default class CreatePlot_FertilizerParameterRecords2 extends NavigationMixin(LightningElement) {
@api recordId;
@track plots = [];
@track fertilizers = [];
@track parameters = [];
@track selectedPlotData = {};

@track applicationUOMOptions = [];
@track mrpUOMOptions = [];
@track recordDate;
@track savedTrialUsageIds = [];


isLoaded = false;
error;

isLoaded = false;
error;

@wire(getObjectInfo, { objectApiName: FERTILIZER_USAGE_OBJECT })
objectInfo;
@wire(getPicklistValues, { recordTypeId: '$objectInfo.data.defaultRecordTypeId', fieldApiName: APP_UOM_FIELD })
appUOMValues({ data, error }) {
    if (data) {
        this.applicationUOMOptions = data.values;
    } else if (error) {
        console.error('Error loading Application UOM picklist values', error);
    }
}

@wire(getPicklistValues, { recordTypeId: '$objectInfo.data.defaultRecordTypeId', fieldApiName: MRP_UOM_FIELD })
mrpUOMValues({ data, error }) {
    if (data) {
        this.mrpUOMOptions = data.values;
    } else if (error) {
        console.error('Error loading MRP UOM picklist values', error);
    }
}

    connectedCallback() {
        // debugger;
        // this.fetchData();
        const today = new Date();
        this.recordDate = today.toISOString().split('T')[0];

        setTimeout(() => {
                if (this.recordId) {
                    console.log('Delayed recordId =>', this.recordId);
                    this.fetchData();
                } else {
                    console.error('recordId still undefined after delay.');
                }
            }, 0); 
    }

    fetchData() {
        debugger;
        console.log('recordId ==>',this.recordId);

        getTrialPlotData({ trialId: this.recordId })
            .then(result => {
                this.isLoaded = true;
                this.plots = result.plots;
                this.fertilizers = result.fertilizers;
                this.parameters = result.parameters;  
                
                console.log('Plots:', this.plots);
                console.log('Fertilizers:', this.fertilizers);
                console.log('Parameters:', this.parameters);
            })
            .catch(error => {
                this.error = error;
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Error loading data',
                    message: error.body ? error.body.message : error.message,
                    variant: 'error'
                }));
            });
    }
    
    
    handleRecordDateChange(event) {
        this.recordDate = event.target.value;
    }
    handleFertilizerChange(event) {
    const { plotId, fertId, field } = event.target.dataset;
    const value = event.target.value;

    if (!this.selectedPlotData[plotId]) {
        this.selectedPlotData[plotId] = { fertilizers: {}, parameters: {} };
    }
    if (!this.selectedPlotData[plotId].fertilizers[fertId]) {
        this.selectedPlotData[plotId].fertilizers[fertId] = {};
    }
    this.selectedPlotData[plotId].fertilizers[fertId][field] = value;
    }

    handleParameterChange(event) {
        const { plotId, paramId } = event.target.dataset;
        const value = event.target.value;

        if (!this.selectedPlotData[plotId]) {
            this.selectedPlotData[plotId] = { fertilizers: {}, parameters: {} };
        }
        if (!this.selectedPlotData[plotId].parameters[paramId]) {
            this.selectedPlotData[plotId].parameters[paramId] = {};
        }
        this.selectedPlotData[plotId].parameters[paramId].rate = value;
    }
    handleCheckboxChange(event) {
        const { plotId, recordId, type } = event.target.dataset;
        const isChecked = event.target.checked;
    
        if (!this.selectedPlotData[plotId]) {
            this.selectedPlotData[plotId] = { fertilizers: {}, parameters: {} };
        }
    
        if (type === 'fertilizer') {
            if (!this.selectedPlotData[plotId].fertilizers[recordId]) {
                this.selectedPlotData[plotId].fertilizers[recordId] = {};
            }
            this.selectedPlotData[plotId].fertilizers[recordId].selected = isChecked;
        } else if (type === 'parameter') {
            if (!this.selectedPlotData[plotId].parameters[recordId]) {
                this.selectedPlotData[plotId].parameters[recordId] = {};
            }
            this.selectedPlotData[plotId].parameters[recordId].selected = isChecked;
        }
    
        this.updateInputEnableState(plotId);
    }
    
    updateInputEnableState(plotId) {
        this.fertilizers.forEach(fert => {
            const fertId = fert.Id;
            const isSelected = this.selectedPlotData[plotId]?.fertilizers[fertId]?.selected || false;
    
            const rateInput = this.template.querySelector(`lightning-input[data-field="rate"][data-plot-id="${plotId}"][data-fert-id="${fertId}"]`);
            const mrpQtyInput = this.template.querySelector(`lightning-input[data-field="mrpQty"][data-plot-id="${plotId}"][data-fert-id="${fertId}"]`);
            const appUOM = this.template.querySelector(`lightning-combobox[data-field="appUOM"][data-plot-id="${plotId}"][data-fert-id="${fertId}"]`);
            const mrpUOM = this.template.querySelector(`lightning-combobox[data-field="mrpUOM"][data-plot-id="${plotId}"][data-fert-id="${fertId}"]`);
    
            if (rateInput) rateInput.disabled = !isSelected;
            if (mrpQtyInput) mrpQtyInput.disabled = !isSelected;
            if (appUOM) appUOM.disabled = !isSelected;
            if (mrpUOM) mrpUOM.disabled = !isSelected;
        });
    
        this.parameters.forEach(param => {
            const paramId = param.Id;
            const isSelected = this.selectedPlotData[plotId]?.parameters[paramId]?.selected || false;
    
            const rateInput = this.template.querySelector(`lightning-input[data-param-id="${paramId}"][data-plot-id="${plotId}"]`);
            if (rateInput) rateInput.disabled = !isSelected;
        });
    }
    
    handleFertilizerSave(event) {
        const plotId = event.target.dataset.plotId;
        const rows = this.template.querySelectorAll(`lightning-input[data-type="fertilizer"][data-plot-id="${plotId}"]`);
    
        let selectedFerts = [];
    
        rows.forEach(checkbox => {
            if (checkbox.checked) {
                const fertId = checkbox.dataset.recordId;
    
                const rateInput = this.template.querySelector(`lightning-input[data-field="rate"][data-plot-id="${plotId}"][data-fert-id="${fertId}"]`);
                const mrpQtyInput = this.template.querySelector(`lightning-input[data-field="mrpQty"][data-plot-id="${plotId}"][data-fert-id="${fertId}"]`);
                const appUOMCombo = this.template.querySelector(`lightning-combobox[data-field="appUOM"][data-plot-id="${plotId}"][data-fert-id="${fertId}"]`);
                const mrpUOMCombo = this.template.querySelector(`lightning-combobox[data-field="mrpUOM"][data-plot-id="${plotId}"][data-fert-id="${fertId}"]`);
    
                selectedFerts.push({
                    Fertilizer__c: fertId,
                    Plot_Treatment__c: plotId,
                    Application_Rate__c: rateInput?.value || null,
                    Application_UOM__c: appUOMCombo?.value || null,
                    MRP_UOM__c: mrpUOMCombo?.value || null,
                    MRP_Quantity__c: mrpQtyInput?.value || null
                });
            }
        });
    
        if (selectedFerts.length > 0) {
            saveFertilizerApplications({ applications: selectedFerts })
                .then(() => {
                    this.showToast('Success', 'Fertilizer applications saved successfully', 'success');
                })
                .catch(error => {
                    this.showToast('Error', error.body.message, 'error');
                });
        } else {
            this.showToast('Warning', 'Please select at least one fertilizer row.', 'warning');
        }
    }
    
    handleParameterSave(event) {
        const plotId = event.target.dataset.plotId;
        const rows = this.template.querySelectorAll(`lightning-input[data-type="parameter"][data-plot-id="${plotId}"]`);
    
        let selectedParams = [];
    
        rows.forEach(checkbox => {
            if (checkbox.checked) {
                const paramId = checkbox.dataset.recordId;
    
                const rateInput = this.template.querySelector(`lightning-input[data-param-id="${paramId}"][data-plot-id="${plotId}"]`);
    
                selectedParams.push({
                    Parameter__c: paramId,
                    Plot_Treatment__c: plotId,
                    Application_Rate__c: rateInput?.value || null
                });
            }
        });
    
        if (selectedParams.length > 0) {
            saveParameterApplications({ applications: selectedParams })
                .then(() => {
                    this.showToast('Success', 'Parameter applications saved successfully', 'success');
                })
                .catch(error => {
                    this.showToast('Error', error.body.message, 'error');
                });
        } else {
            this.showToast('Warning', 'Please select at least one parameter row.', 'warning');
        }
    }
    
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title,
            message,
            variant
        }));
    }
    
    renderedCallback() {
        this.plots.forEach(plot => {
            this.updateInputEnableState(plot.Id);
        });
    }
    
    getPlotNameById(plotId) {
        const plot = this.plots.find(p => p.Id === plotId);
        return plot?.Name || plotId;
    }

    
    handleSaveAndExit() {
    this.processSave('exit');
    }

    handleSaveAndNext() {
        this.processSave('next');
    }

    
    
processSave(action) {
    let allFerts = [];
    let allParams = [];

    if (!this.recordId) {
        this.showToast('Error', 'Trial Record ID is missing.', 'error');
        return;
    }

    for (let plotId in this.selectedPlotData) {
        const plot = this.selectedPlotData[plotId];
        if (!plot) continue;
        const plotName = this.getPlotNameById(plotId);

        for (let fertId in plot.fertilizers) {
            const fertData = plot.fertilizers[fertId];
            if (fertData?.selected) {
                const rateVal = fertData.rate?.toString() || '';
                const mrpQtyVal = fertData.mrpQty?.toString() || '';
                const rateLength = rateVal.replace('.', '').length;
                const mrpQtyLength = mrpQtyVal.replace('.', '').length;
                const fertObj = this.fertilizers.find(f => f.Id === fertId);
                const fertName = fertObj?.Name || 'Unknown';

                if (rateLength > 18) {
                    this.showToast('Error', `Application Rate for Fertilizer "${fertName}" in Plot "${plotName}" exceeds 18 digits`, 'error');
                    return;
                }

                if (mrpQtyLength > 18) {
                    this.showToast('Error', `MRP Quantity for Fertilizer "${fertName}" in Plot "${plotName}" exceeds 18 digits`, 'error');
                    return;
                }

                allFerts.push({
                    Fertilizer__c: fertId,
                    Plot_Treatment__c: plotId,
                    Application_Rate__c: fertData.rate || null,
                    Application_UOM__c: fertData.appUOM || null,
                    MRP_UOM__c: fertData.mrpUOM || null,
                    MRP_Quantity__c: fertData.mrpQty || null
                });
            }
        }

        for (let paramId in plot.parameters) {
            const paramData = plot.parameters[paramId];
            if (paramData?.selected) {
                allParams.push({
                    Parameter__c: paramId,
                    Plot_Treatment__c: plotId,
                    Application_Rate__c: paramData.rate || null
                });
            }
        }
    }

    if (allFerts.length === 0 && allParams.length === 0) {
        this.showToast('Warning', 'No data selected to save.', 'warning');
        return;
    }

    this.isLoaded = false;
    this.showToast('Info', 'Saving data, please wait...', 'info');

    createTrialUsage({ trialId: this.recordId, recordDate: this.recordDate })
        .then(trialUsageId => {
            const promises = [];

            if (allFerts.length > 0) {
                const fertWithUsage = allFerts.map(f => ({ ...f, Trial_Usage__c: trialUsageId }));
                promises.push(saveFertilizerApplications({ applications: fertWithUsage }));
            }

            if (allParams.length > 0) {
                const paramWithUsage = allParams.map(p => ({ ...p, Trial_Usage__c: trialUsageId }));
                promises.push(saveParameterApplications({ applications: paramWithUsage }));
            }

           
            this.savedTrialUsageIds.push(trialUsageId);

            return Promise.all(promises);
        })
        .then(() => {
            if (action === 'exit') {
                this.showToast('Success', 'All pages saved successfully.', 'success');
                this[NavigationMixin.Navigate]({
                    type:'standard__recordPage',
                    attributes:{
                        recordId:this.recordId,
                        objectApiName:'Trial__c',
                        actionName:'view'
                    }
                })

            } else {
                this.showToast('Success', 'Saved current page. Please proceed with next.', 'success');
            }

            this.selectedPlotData = {};
            this.recordDate = new Date().toISOString().split('T')[0];
            this.fetchData();
        })
        .catch(error => {
    this.isLoaded = true;
    let msg = 'Error saving applications.';

    if (error && error.body && typeof error.body.message === 'string') {
        msg = error.body.message;
    }
    // fallback for generic errors
    else if (error && error.message) {
        msg = error.message;
    }

    this.showToast('Error', msg, 'error');
});

}


}