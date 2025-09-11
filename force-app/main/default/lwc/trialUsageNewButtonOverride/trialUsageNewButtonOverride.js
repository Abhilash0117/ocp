// import { LightningElement, track, wire, api } from 'lwc';
// import { CurrentPageReference } from 'lightning/navigation';
// import { ShowToastEvent } from 'lightning/platformShowToastEvent';
// import { NavigationMixin } from 'lightning/navigation';
// import { getPicklistValues, getObjectInfo } from 'lightning/uiObjectInfoApi';

// import TRIAL_USAGE_OBJECT from '@salesforce/schema/Trial_Usage__c';
// import PLOT1_FIELD from '@salesforce/schema/Trial_Usage__c.Plot_1_Product_Used__c';
// import PARAMETERS_FIELD from '@salesforce/schema/Trial_Usage__c.Parameters__c';
// import MOMENT_FIELD from '@salesforce/schema/Trial_Usage__c.Moment_Of_Application__c';

// import saveTrialUsage from '@salesforce/apex/trialUsageNewButtonOverride_Controller.saveTrialUsage';
// import getTrialUsageById from '@salesforce/apex/trialUsageNewButtonOverride_Controller.getExistingTrialUsageRecord';

export default class TrialUsageNewButtonOverride extends NavigationMixin(LightningElement) {
    // @track productOptions = [];
    // @track selectedProducts = [];
    // @track selectedPlot2 = [];
    // @track selectedParameters = [];
    // @track selectedMoment = '';
    // @track momentOptions = [];
    // @track parameterOptions = [];

    // @track visibleFieldList = [];
    // @track plot2FieldList = [];
    // @track parameterFieldList = [];
    // @track fieldValues = {};
    // @track isRecordSaved = false;

    // @api recordId;
    // @track trialId = '';
    // @track isTrialAutoPopulated = false;

    // isPicklistLoaded = false;
    // showFields = false;
    // showPlot2Fields = false;
    // showParameterFields = false;

    // plot1FieldMap = {
    //     DAP: ['Plot_1_DAP_Application_Rate__c', 'Plot_1_DAP_UOM__c'],
    //     Urea: ['Plot_1_Urea_Application_Rate__c', 'Plot_1_Urea_UOM__c'],
    //     NPK: ['Plot_1_NPK_Application_Rate__c', 'Plot_1_NPK_UOM__c'],
    //     SSP: ['Plot_1_SSP_Application_Rate__c', 'Plot_1_SSP_UOM__c'],
    //     TSP: ['Plot_1_TSP_Application_Rate__c', 'Plot_1_TSP_UOM__c']
    // };

    // plot2FieldMap = {
    //     DAP: ['Plot_2_DAP_Application_Rate__c', 'Plot_2_DAP_UOM__c'],
    //     Urea: ['Plot_2_Urea_Application_Rate__c', 'Plot_2_Urea_UOM__c'],
    //     NPK: ['Plot_2_NPK_Application_Rate__c', 'Plot_2_NPK_UOM__c'],
    //     SSP: ['Plot_2_SSP_Application_Rate__c', 'Plot_2_SSP_UOM__c'],
    //     TSP: ['Plot_2_TSP_Application_Rate__c', 'Plot_2_TSP_UOM__c']
    // };

    // parameterFieldMap = {
    //     "Partial Factor Productivity (PFP)": ['PFP_Application_Rate__c', 'PFP_UOM__c'],
    //     "Thousand Grain Weight (PMG)": ['PMG_Application_Rate__c', 'PMG_UOM__c'],
    //     "Yield (t/ha)": ['Yield_Application_Rate__c', 'Yield_UOM__c'],
    //     "Nutrient Release Progression": ['NRP_Application_Rate__c', 'NRP_UOM__c'],
    //     "Crop Quality Attributes": ['CQA_Application_Rate__c', 'CQA_UOM__c'],
    //     "Ca/Mg Ratio": ['Ca_Mg_Ratio_Application_Rate__c', 'Ca_Mg_Ratio_UOM__c'],
    //     "Mg/K Ratio": ['Mg_K_Ratio_Application_Rate__c', 'Mg_K_Ratio_UOM__c'],
    //     "Ca/K Ratio": ['Ca_K_Ratio_Application_Rate__c', 'Ca_K_Ratio_UOM__c'],
    //     "Return on Investment (ROI)": ['ROI_Application_Rate__c', 'ROI_UOM__c'],
    //     "Crop Emergence Rate (%)": ['CER_Application_Rate__c', 'CER_UOM__c'],
    //     "Plant Height (cm)": ['Plant_Height_Application_Rate__c', 'Plant_Height_UOM__c'],
    //     "Pest and Disease Incidence (%)": ['P_D_Incidence_Application_Rate__c', 'P_D_Incidence_UOM__c'],
    //     "Water Use Efficiency (WUE)": ['WUE_Application_Rate__c', 'WUE_UOM__c'],
    //     "Nutrient Uptake Efficiency": ['NUE_Application_Rate__c', 'NUE_UOM__c'],
    //     "Soil Organic Matter Change (%)": ['SOM_Change_Application_Rate__c', 'SOM_Change_UOM__c'],
    //     "Harvest Index (HI)": ['HI_Application_Rate__c', 'HI_UOM__c'],
    //     "Time to Maturity (days)": ['T_to_M_Application_Rate__c', 'T_to_M_UOM__c'],
    //     "Soil Health Indicators": ['SH_Indicators_Application_Rate__c', 'SH_Indicators_UOM__c'],
    //     "Economic Feasibility": ['Economic_Feasibility_Application_Rate__c', 'Economic_Feasibility_UOM__c']
    // };

    // connectedCallback() {
    //     if (this.recordId) {
    //         this.loadTrialUsageData();
    //     }
    // }

    // @wire(getObjectInfo, { objectApiName: TRIAL_USAGE_OBJECT }) objectInfo;

    // @wire(CurrentPageReference)
    // setCurrentPageReference(currentPageReference) {
    //     if (currentPageReference) {
    //         const state = currentPageReference.state;

    //         if (state?.c__trialId) {
    //             this.trialId = state.c__trialId;
    //             this.isTrialAutoPopulated = true;
    //         }

    //         if (state?.recordId && !this.recordId) {
    //             this.trialId = state.recordId;
    //             this.isTrialAutoPopulated = true;
    //         }
    //     }
    // }

    // @wire(getPicklistValues, { recordTypeId: '$objectInfo.data.defaultRecordTypeId', fieldApiName: PLOT1_FIELD })
    // plot1PicklistHandler({ data }) {
    //     if (data) {
    //         this.productOptions = data.values.map(item => ({ label: item.label, value: item.value }));
    //         this.isPicklistLoaded = true;
    //     }
    // }

    // @wire(getPicklistValues, { recordTypeId: '$objectInfo.data.defaultRecordTypeId', fieldApiName: PARAMETERS_FIELD })
    // parameterPicklistHandler({ data }) {
    //     if (data) {
    //         this.parameterOptions = data.values.map(item => ({ label: item.label, value: item.value }));
    //     }
    // }

    // @wire(getPicklistValues, { recordTypeId: '$objectInfo.data.defaultRecordTypeId', fieldApiName: MOMENT_FIELD })
    // momentPicklistHandler({ data }) {
    //     if (data) {
    //         this.momentOptions = data.values.map(item => ({ label: item.label, value: item.value }));
    //     }
    // }

    // async loadTrialUsageData() {
    //     try {
    //         const record = await getTrialUsageById({ recordId: this.recordId });

    //         this.trialId = record.Trial__c;
    //         this.selectedProducts = record.Plot_1_Product_Used__c ? record.Plot_1_Product_Used__c.split(';') : [];
    //         this.selectedPlot2 = record.Plot_2_Product_Used__c ? record.Plot_2_Product_Used__c.split(';') : [];
    //         this.selectedParameters = record.Parameters__c ? record.Parameters__c.split(';') : [];
    //         this.selectedMoment = record.Moment_Of_Application__c;

    //         const allFields = [
    //             ...this.flattenFieldMap(this.plot1FieldMap),
    //             ...this.flattenFieldMap(this.plot2FieldMap),
    //             ...this.flattenFieldMap(this.parameterFieldMap)
    //         ];

    //         allFields.forEach(apiName => {
    //             if (record.hasOwnProperty(apiName)) {
    //                 this.fieldValues[apiName] = record[apiName];
    //             }
    //         });

    //         this.rebuildAllFieldLists(); 
    //     } catch (error) {
    //         console.error('Error loading Trial Usage:', error);
    //     }
    // }

    // flattenFieldMap(fieldMap) {
    //     return Object.values(fieldMap).flat();
    // }

    // handleInputChange(event) {
    //     const fieldName = event.target.dataset.id;
    //     const newValue = event.target.value;
    //     this.fieldValues[fieldName] = newValue;
    //     this.rebuildAllFieldLists();
    // }

    // rebuildAllFieldLists() {
    //     this.buildVisibleFields(this.selectedProducts, 'visibleFieldList', 'showFields', this.plot1FieldMap);
    //     this.buildVisibleFields(this.selectedPlot2, 'plot2FieldList', 'showPlot2Fields', this.plot2FieldMap);
    //     this.buildVisibleFields(this.selectedParameters, 'parameterFieldList', 'showParameterFields', this.parameterFieldMap);
    // }

    // handleProductChange(event) {
    //     this.selectedProducts = event.detail.value;
    //     this.buildVisibleFields(this.selectedProducts, 'visibleFieldList', 'showFields', this.plot1FieldMap);
    // }

    // handlePlot2Change(event) {
    //     this.selectedPlot2 = event.detail.value;
    //     this.buildVisibleFields(this.selectedPlot2, 'plot2FieldList', 'showPlot2Fields', this.plot2FieldMap);
    // }

    // handleParameterChange(event) {
    //     this.selectedParameters = event.detail.value;
    //     this.buildVisibleFields(this.selectedParameters, 'parameterFieldList', 'showParameterFields', this.parameterFieldMap);
    // }

    // handleMomentChange(event) {
    //     this.selectedMoment = event.detail.value;
    // }

    // buildVisibleFields(selectedValues, fieldListName, flagName, mapSource) {
    //     const fields = [];
    //     selectedValues.forEach(key => {
    //         const apiNames = mapSource[key];
    //         if (apiNames) {
    //             apiNames.forEach(apiName => {
    //                 const label = `${key} ${apiName.replace('__c', '').replace(/_/g, ' ')}`;
    //                 const value = this.fieldValues[apiName] || '';
    //                 fields.push({ apiName, label, value });
    //             });
    //         }
    //     });
    //     this[fieldListName] = fields;
    //     this[flagName] = fields.length > 0;
    // }

    // buildRecordInput() {
    //     const recordInput = {};

    //     if (this.trialId) {
    //         recordInput['Trial__c'] = this.trialId;
    //     }

    //     [...this.visibleFieldList, ...this.plot2FieldList, ...this.parameterFieldList].forEach(field => {
    //         if (this.fieldValues.hasOwnProperty(field.apiName)) {
    //             recordInput[field.apiName] = this.fieldValues[field.apiName];
    //         }
    //     });

    //     if (this.selectedProducts.length) {
    //         recordInput['Plot_1_Product_Used__c'] = this.selectedProducts.join(';');
    //     }
    //     if (this.selectedPlot2.length) {
    //         recordInput['Plot_2_Product_Used__c'] = this.selectedPlot2.join(';');
    //     }
    //     if (this.selectedParameters.length) {
    //         recordInput['Parameters__c'] = this.selectedParameters.join(';');
    //     }
    //     if (this.selectedMoment) {
    //         recordInput['Moment_Of_Application__c'] = this.selectedMoment;
    //     }

    //     if (this.recordId) {
    //         recordInput['Id'] = this.recordId; 
    //     }

    //     return recordInput;
    // }

    // async handleSave() {
    //     if (!this.trialId) {
    //         this.dispatchEvent(new ShowToastEvent({
    //             title: 'Missing Trial',
    //             message: 'Please select or enter the Trial before saving.',
    //             variant: 'warning'
    //         }));
    //         return;
    //     }

    //     try {
    //         const fieldMap = this.buildRecordInput();
    //         const isValidUsageId = this.recordId && this.recordId.startsWith('a07');

    //         if (isValidUsageId && !this.isTrialAutoPopulated) {
    //             fieldMap.Id = this.recordId;
    //         }

    //         const savedRecordId = await saveTrialUsage({ fieldMap });

    //         this.dispatchEvent(new ShowToastEvent({
    //             title: 'Success',
    //             message: `Trial Usage ${this.recordId && !this.isTrialAutoPopulated ? 'updated' : 'created'} successfully`,
    //             variant: 'success'
    //         }));

    //         this.dispatchEvent(new CustomEvent('close'));

    //         const targetId = this.isTrialAutoPopulated ? this.trialId : savedRecordId;
    //         const targetObject = this.isTrialAutoPopulated ? 'Trial__c' : 'Trial_Usage__c';

    //         this[NavigationMixin.Navigate]({
    //             type: 'standard__recordPage',
    //             attributes: {
    //                 recordId: targetId,
    //                 objectApiName: targetObject,
    //                 actionName: 'view'
    //             }
    //         }, true); // ✅ force reload

    //     } catch (error) {
    //         this.dispatchEvent(new ShowToastEvent({
    //             title: 'Error',
    //             message: error.body?.message || error.message,
    //             variant: 'error'
    //         }));
    //     }
    // }

    // handleSaveClick() {
    //     this.handleSave();
    // }

    // handleTrialChange(event) {
    //     if (!this.isTrialAutoPopulated) {
    //         this.trialId = event.detail.recordId;
    //     }
    // }

    // handleCancelClick() {
    //     if(this.recordId){
    //         this[NavigationMixin.Navigate]({
    //             type:'standard__recordPage',
    //             attributes:{
    //                 recordId: this.recordId,
    //                 objectApiName:'Trial_Usage__c',
    //                 actionName:'view'
    //             }
    //         }, true);
    //     }else if(this.trialId){
    //         this[NavigationMixin.Navigate]({
    //             type:'standard__recordPage',
    //             attributes:{
    //                 recordId:this.trialId,
    //                 objectApiName:'Trial__c',
    //                 actionName:'view'
    //             }
    //         }, true);
    //     }else{
    //         this[NavigationMixin.Navigate]({
    //             type:'standard__objectPage',
    //             attributes:{
    //                 objectApiName:'Trial_Usage__c',
    //                 actionName:'home'
    //             }
    //         }, true);
    //     }
    // }
}