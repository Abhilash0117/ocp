import { LightningElement, track, api, wire } from 'lwc';
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import CONSENT_FIELD from '@salesforce/schema/Farmer__c.Consent_for_Capturing_Data__c';
import CONSENT_MESSAGE_FIELD from '@salesforce/schema/Farmer__c.Consent_for_Sending_Messages__c';

import FARMER_OBJECT from '@salesforce/schema/Farmer__c';
import createFarmerRecords from '@salesforce/apex/LeadCreationTable_Controller.createFarmerRecords';
import getIndianStates from '@salesforce/apex/LeadCreationTable_Controller.getIndianStates';
import updateFarmerStages from '@salesforce/apex/LeadCreationTable_Controller.updateFarmerStages';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import getCityPicklistOptions from '@salesforce/apex/LeadCreationTable_Controller.getCityPicklistOptions';
import getVillageDistrictOptionsForFarmer from '@salesforce/apex/LeadCreationTable_Controller.getVillageDistrictOptionsForFarmer';
import getDistrictOptionsForFarmland from '@salesforce/apex/LeadCreationTable_Controller.getDistrictOptionsForFarmland';


export default class LeadCreationTable extends NavigationMixin(LightningElement) {
    @track leadRows = [{
        key: 0,sNo: 1, name: '', mobile: '', email: '',
        street: '', city: '', state: '', postalCode: '', country: 'India', countryCode: 'IN', villageDistrict: '',
        selected: false,
        landSizeArea: '', landSizeUOM: '', consent: 'Yes', consentMessage: 'Yes'
    }];

    @track stateOptions = [];
    @track cityOptions = [];
    @track villageDistrictOptions = [];
    @track farmlandDistrictOptions = [];

    @track uomOptions = [
        { label: 'Ha', value: 'Kg/ha' },
        { label: 'Acre', value: 'Kg/acre' },
    ];

    @track consentOptions = [];

    @wire(getObjectInfo, { objectApiName: FARMER_OBJECT })
    objectInfo;

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: CONSENT_FIELD
    })
    wiredConsentValues({ data, error }) {
        debugger;
        console.log('wiredConsentValues invoked:', { data, error });
        if (data) {
            this.consentOptions = data.values;
            if (this.consentOptions && !this.consentOptions.some(option => option.value === 'Yes')) {
                this.consentOptions.unshift({ label: 'Yes', value: 'Yes' });
            }
            console.log('Consent Picklist Loaded:', this.consentOptions);
        } else if (error) {
            console.error('Error loading Consent picklist:', error);
        }
    }

    @track consentMessageOptions = [];

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: CONSENT_MESSAGE_FIELD
    })
    wiredConsentMessageValues({ data, error }) {
        debugger;
        console.log('wiredConsentMessageValues invoked:', { data, error });
        if (data) {
            this.consentMessageOptions = data.values;
            if (this.consentMessageOptions && !this.consentMessageOptions.some(option => option.value === 'Yes')) {
                this.consentMessageOptions.unshift({ label: 'Yes', value: 'Yes' });
            }
            console.log('Consent Message Picklist Loaded:', this.consentMessageOptions);
        } else if (error) {
            console.error('Error loading Consent for Sending Messages picklist:', error);
        }
    }

    stateLabelToCodeMap = {};
    rowIndex = 1;

    @api visitId;

    @api
    addRowFromParent() {
        console.log('Parent called addRowFromParent');
        this.addLeadRow();
    }

    @api resetFormFromParent() {
        console.log('Parent called resetFormFromParent');
        this.resetForm();
    }

    @api saveRecordsFromParent() {
        console.log('Parent called saveRecordsFromParent');
        return new Promise((resolve, reject) => {
            if (!this.hasValidData()) {
                this.showToast('Error', 'Please fill all the fields.', 'error');
                reject(new Error('Please fill all the fields.'));
                return;
            }
            this.saveLeads(reject).then(resolve).catch(reject);
        });
    }

    connectedCallback() {
        debugger;
        console.log('connectedCallback called, loading picklist data');
        this.loadStateOptions();
        this.loadCityOptions();
        this.loadVillageDistrictOptions();
        this.loadFarmlandDistrictOptions();
    }

    async loadStateOptions() {
        console.log('Loading States...');
        try {
            const states = await getIndianStates();
            console.log('States fetched:', states);
            this.stateOptions = states || [];
            this.stateLabelToCodeMap = {};
            this.stateOptions.forEach(state => {
                if (state?.label && state?.value) {
                    this.stateLabelToCodeMap[state.label] = state.value;
                }
            });
            console.log('State Label→Code Map:', this.stateLabelToCodeMap);
        } catch (error) {
            console.error('Failed to load states:', error);
            this.showToast('Error', 'Failed to load states: ' + (error.body?.message || error.message), 'error');
        }
    }

    async loadCityOptions() {
        console.log('Loading Cities...');
        try {
            const cities = await getCityPicklistOptions();
            console.log('Cities fetched:', cities);
            this.cityOptions = cities || [];
        } catch (error) {
            console.error('Failed to load cities:', error);
            this.showToast('Error', 'Failed to load cities: ' + (error.body?.message || error.message), 'error');
        }
    }

    async loadVillageDistrictOptions() {
        console.log('Loading Village/District Options for Farmer...');
        try {
            this.villageDistrictOptions = await getVillageDistrictOptionsForFarmer();
            console.log('Village/District Options:', this.villageDistrictOptions);
        } catch (error) {
            console.error('Failed to load village/district values for Farmer:', error);
            this.showToast('Error', 'Failed to load village/district values for Farmer: ' + (error.body?.message || error.message), 'error');
        }
    }

    async loadFarmlandDistrictOptions() {
        console.log('Loading District Options for Farmland...');
        try {
            this.farmlandDistrictOptions = await getDistrictOptionsForFarmland();
            console.log('Farmland District Options:', this.farmlandDistrictOptions);
        } catch (error) {
            console.error('Failed to load district values for Farmland:', error);
            this.showToast('Error', 'Failed to load district values for Farmland: ' + (error.body?.message || error.message), 'error');
        }
    }

    addLeadRow() {
        debugger;

        const lastRowIndex = this.leadRows.length - 1;
        const lastRow = this.leadRows[lastRowIndex];

         const requiredFields = [
            'name', 'mobile','landSizeArea', 'landSizeUOM'
        ];

        const emptyFields = requiredFields.filter(f => !lastRow[f] || String(lastRow[f]).trim() === '');

        if (emptyFields.length > 0) {
        this.showToast(
            'Info',
            `Please fill all the fields in row ${lastRowIndex + 1} before adding a new row.`,
            'info'
        );
        return; 
    }

        console.log('Adding new farmer row, current rowIndex:', this.rowIndex);
        const newIndex = this.leadRows.length + 1;
        this.leadRows = [
            ...this.leadRows,
            {
                key: this.rowIndex++, sNo: newIndex, name: '', mobile: '', email: '',
                street: '', city: '', state: '', postalCode: '', country: 'India', countryCode: 'IN', villageDistrict: '',
                selected: false,
                landSizeArea: '', landSizeUOM: '', consent: 'Yes', consentMessage: 'Yes'
            }
        ];
        console.log('Rows after add:', this.leadRows);
    }

    handleInputChange(event) {
        debugger;
        const index = event.target.dataset.index;
        const field = event.target.dataset.field;
        const value = event.target.value;
        console.log('handleInputChange:', { index, field, value });

        if (index !== undefined && this.leadRows[index]) {
            this.leadRows[index][field] = value;
            this.leadRows = [...this.leadRows];
            console.log('Updated leadRows:', this.leadRows);
        }
    }

    handleCheckboxChange(event) {
        const index = event.target.dataset.index;
        const field = event.target.dataset.field;
        const value = event.target.checked;
        console.log('handleCheckboxChange:', { index, field, value });

        if (index !== undefined && this.leadRows[index]) {
            this.leadRows[index][field] = value;
            this.leadRows = [...this.leadRows];
            console.log('Updated leadRows after checkbox change:', this.leadRows);
        }
    }

    handleStateChange(event) {
        debugger;
        const index = event.target.dataset.index;
        const value = event.detail.value;
        console.log('handleStateChange:', { index, value });

        if (index !== undefined && this.leadRows[index]) {
            this.leadRows[index].state = value;
            this.leadRows = [...this.leadRows];
            console.log('Updated leadRows after state change:', this.leadRows);
        }
    }

    allowOnlyDigits(event) {
        const charCode = event.which ?? event.keyCode;
        console.log('allowOnlyDigits keyCode:', charCode);
        if (charCode < 48 || charCode > 57) {
            event.preventDefault();
        }
    }

    async saveLeads(rejectCallback) {
        debugger;
        console.log('saveLeads called, current leadRows:', JSON.stringify(this.leadRows, null, 2));

        try {
            const farmersToSave = this.leadRows.map(row => ({
                ...row,
                sNo: row.sNo,
                country: 'India',
                countryCode: 'IN',
                state: this.stateLabelToCodeMap[row.state] || row.state || '',
                farmerStage: row.selected ? 'Demo Showcased' : null,
                consent: row.consent,
                consentMessage: row.consentMessage
            }));

            console.log('farmersToSave:', farmersToSave);

            const farmerIds = await createFarmerRecords({ farmers: farmersToSave, visitId: this.visitId });
            console.log('Farmer records created with IDs:', farmerIds);

            this.showToast('Success', 'Farmers created successfully.', 'success');

            const selectedIds = [];
            for (let i = 0; i < this.leadRows.length; i++) {
                if (this.leadRows[i].selected && farmerIds[i]) {
                    selectedIds.push(farmerIds[i]);
                }
            }
            console.log('Selected farmer IDs for stage update:', selectedIds);

            if (selectedIds.length > 0) {
                await updateFarmerStages({ farmerIds: selectedIds });
                console.log('Farmer stages updated successfully');
            }

            this.resetForm();
        } catch (error) {
            console.error('Error in saveLeads:', error);
            let message = error.body?.message || error.message || 'Unknown error occurred.';
            if (message.includes('DUPLICATES_DETECTED')) {
                message = 'A farmer with this mobile number already exists. Please use a different number.';
            }
            this.showToast('Error', message, 'error');
            if (rejectCallback) rejectCallback(error);
        }

    }

    resetForm() {
        debugger
        console.log('Resetting form');
        this.leadRows = [{
            key: 0,sNo: 1, name: '', mobile: '', email: '',
            street: '', city: '', state: '', postalCode: '', country: 'India', countryCode: 'IN', villageDistrict: '',
            selected: false, landSizeArea: '', landSizeUOM: '', consent: 'Yes', consentMessage: 'Yes'
        }];
        this.rowIndex = 1;
        console.log('Form reset, leadRows:', this.leadRows);
    }

    recalcSerials() {
    this.leadRows = this.leadRows.map((row, idx) => {
        return { ...row, sNo: idx + 1 };
    });
}


    handleDeleteRow(event) {
        const index = parseInt(event.target.dataset.index, 10);
        console.log('handleDeleteRow:', index);
        if (isNaN(index)) return;

        if (this.leadRows.length === 1) {
            this.resetForm();
        } else {
            this.leadRows.splice(index, 1);
            this.leadRows = [...this.leadRows];
            this.recalcSerials();
        }
        console.log('leadRows after delete:', this.leadRows);
    }

    showToast(title, message, variant) {
        console.log('showToast called:', { title, message, variant });
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
@api
hasEmptyRows() {
    return this.leadRows.slice(1).some(row => {
        const requiredFields = [
            'name', 'mobile', 'landSizeArea', 'landSizeUOM'
        ];

        return requiredFields.every(field => {
            const value = row[field];
            return !value || String(value).trim() === '';
        });
    });
}

    @api
hasValidData() {
    console.log('Validating data...');
    if (!this.leadRows || this.leadRows.length === 0) return false;

    let hasAtLeastOneFilledRow = false;

    for (let i = 0; i < this.leadRows.length; i++) {
        const row = this.leadRows[i];
        const requiredFields = [
            'name', 'mobile','landSizeArea', 'landSizeUOM'
        ];

        const allRequiredEmpty = requiredFields.every(field => {
            const value = row[field];
            return value === undefined || value === null || String(value).trim() === '';
        });

        if (allRequiredEmpty) {
            
            continue;
        }

        hasAtLeastOneFilledRow = true;

        
        const missingFields = requiredFields.filter(field => {
            const value = row[field];
            return value === undefined || value === null || String(value).trim() === '';
        });

        if (missingFields.length > 0) {
            console.error(`Validation failed in row ${i + 1}: missing ${missingFields.join(', ')}`, row);
            this.showToast(
                'Info',
                `Row ${i + 1}: Please fill the following required fields : ${missingFields.join(' ,  ')}`,
                'info'
            );
            return false;
        }

        if (!/^\d{10}$/.test(row.mobile)) {
            console.error(`Validation failed in row ${i + 1}: invalid mobile`, row.mobile);
            this.showToast('Error', `Row ${i + 1}: Mobile number must be exactly 10 digits.`, 'error');
            return false;
        }

         if (row.email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(row.email)) {
            console.error(`Validation failed in row ${i + 1}: invalid email`, row.email);
            this.showToast('Error', `Row ${i + 1}: Please enter a valid email address.`, 'error');
            return false;
        }

         if (row.postalCode) {
        const postal = row.postalCode.trim();
        if (!/^\d{6}$/.test(postal)) {
            this.showToast('Error', `Row ${i + 1}: Postal code must be exactly 6 digits.`, 'error');
            return false;
        }
    }

    }

    if (!hasAtLeastOneFilledRow) {
        console.warn('No valid farmer rows found');
        return false;
    }

    //for duplicate mobile nums check
    const mobileCounts = {};
    for (let row of this.leadRows) {
        const mobile = row.mobile?.trim();
        if (mobile) {
            mobileCounts[mobile] = (mobileCounts[mobile] || 0) + 1;
        }
    }

    const hasDuplicateMobile = Object.values(mobileCounts).some(count => count > 1);
    if (hasDuplicateMobile) {
        console.error('Validation failed: duplicate mobile numbers detected');
        this.showToast('Error', 'Duplicate mobile numbers are not allowed.', 'error');
        return false;
    }

    console.log('Validation passed successfully');
    return true;
}

}