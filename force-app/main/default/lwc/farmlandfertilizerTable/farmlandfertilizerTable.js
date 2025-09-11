import { LightningElement, api, track, wire } from 'lwc';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import FERTILIZER_USAGE_OBJECT from '@salesforce/schema/Fertilizer_Usage__c';
import CONSUMPTION_UOM_FIELD from '@salesforce/schema/Fertilizer_Usage__c.Consumption_UOM__c';
import MRP_UOM_FIELD from '@salesforce/schema/Fertilizer_Usage__c.MRP_UOM__c';
import STOCK_UOM_FIELD from '@salesforce/schema/Fertilizer_Usage__c.Current_Stock_UOM__c';
import MARGIN_UOM_FIELD from '@salesforce/schema/Fertilizer_Usage__c.Margin_UOM__c';
import ANNUAL_TRADED_UOM_FIELD from '@salesforce/schema/Fertilizer_Usage__c.Annual_Traded_UOM__c';

const PAGE_SIZE = 10;

export default class FarmlandfertilizerTable extends LightningElement {
@track annualTradedUomOptions = [];
@api sectionType;
@track draftValues = [];
@track uomOptions = [];
@track allStockUomOptions = [];
@track validationErrors = {};
_rows = [];
currentPage = 1;
pagedRows = [];
totalPages = 1;
recordTypeId;
@track pageDataCache = {};
@track currentPageValues = {};

constructor() {
    super();
    this._rows = [];
    this.pagedRows = [];
    this.validationErrors = {};
}

    fieldMappings = {
    'consumptionQuantity': 'Consumption_Quantity__c',
    'consumptionUOM': 'Consumption_UOM__c',
    'mrpQuantity': 'MRP_Quantity__c',
    'mrpUOM': 'MRP_UOM__c',
    'currentStock': 'Current_Stock__c',
    'currentStockUOM': 'Current_Stock_UOM__c',
    'dealerMargin': 'Dealer_Margin_Quantity__c',
    'marginUOM': 'Margin_UOM__c',
    'annualTradedVol': 'Annual_Traded_Vol_Kg_Quantity__c',
    'feedback': 'Feedback__c',
    'annualTradedUOM': 'Annual_Traded_UOM__c'
};

get disablePrev() {
    return this.currentPage <= 1;
}

get disableNext() {
    return this.currentPage >= this.totalPages  || this.totalpages <= 1;
}

get totalPages() {
return Math.max(1, Math.ceil(this._rows.length / PAGE_SIZE));
}

@wire(getObjectInfo, { objectApiName: FERTILIZER_USAGE_OBJECT })
objectInfo({ data, errors }) {
    if (data) {
        this.recordTypeId = data.defaultRecordTypeId;
    } else if (errors) {
        console.error('Object Info errors:', errors);
    }
}

@wire(getPicklistValues, { recordTypeId: '$recordTypeId', fieldApiName: CONSUMPTION_UOM_FIELD })
wiredConsumptionUOM(result) {
    this.processPicklistValues(result);
}

@wire(getPicklistValues, { recordTypeId: '$recordTypeId', fieldApiName: MRP_UOM_FIELD })
wiredMRPUOM(result) {
    this.processPicklistValues(result);
}

@wire(getPicklistValues, { recordTypeId: '$recordTypeId', fieldApiName: MARGIN_UOM_FIELD })
wiredMarginUOM(result) {
    this.processPicklistValues(result);
}

@wire(getPicklistValues, { recordTypeId: '$recordTypeId', fieldApiName: STOCK_UOM_FIELD })
wiredStockUOM({ data, errors }) {
    if (data) {
        const defaultOption = { label: '--Select UOM--', value: '' };
        this.allStockUomOptions = [defaultOption, ...data.values];
        this.updateStockUomOptions();
    } else if (errors) {
        console.error('Stock UOM errors:', errors);
    }
}

@wire(getPicklistValues,{recordTypeId : '$recordTypeId', fieldApiName : ANNUAL_TRADED_UOM_FIELD})
wiredAnnualTradedUOM({ data, errors }) {
    if(data){
        const defaultOption = { label: '--Select UOM--', value: '' };
        this.annualTradedUomOptions = [defaultOption, ...data.values.map(v => ({ label: v.label, value: v.value }))];
    }else if(errors){
        console.error('Annual Traded UOM errors:', errors);
    }
}


processPicklistValues({ data, errors }) {
if (data) {
    const defaultOption = { label: '--Select UOM--', value: '' };
    const picklistOptions = data.values.map(d => ({ label: d.label, value: d.value }));
    const existingValues = this.uomOptions.filter(o => o.value !== '').map(o => o.value);
    const newUniqueOptions = picklistOptions.filter(o => !existingValues.includes(o.value));

    if (this.uomOptions.length === 0) {
        this.uomOptions = [defaultOption, ...newUniqueOptions];
    } else {
        this.uomOptions = [...this.uomOptions, ...newUniqueOptions];
    }
    
    this.uomOptions.sort((a, b) => {
        if (a.value === '') return -1;
        if (b.value === '') return 1;
        return a.label.localeCompare(b.label);
    });
} else if (errors) {
    console.error('Picklist Errors:', errors);
}
}

get consumptionUomOptions() {
    if (this.sectionType === 'Secondary/Micronutrients') {
        return [
            { label: '--Select UOM--', value: '' },
            { label: 'Kg/Ha', value: 'Kg/Ha' },
            { label: 'Kg/Acre', value: 'Kg/Acre' }
           
        ];
    } else if (this.sectionType === 'Nano Fertilizer') {
        return [
            { label: '--Select UOM--', value: '' },
            { label: 'ml/acre', value: 'ml/acre' },
            { label: 'ml/ha', value: 'ml/ha' }
        ];
    }
    
}

    get mrpUomOptions() {
    if (this.sectionType === 'Secondary/Micronutrients') {
        return [
            { label: '--Select UOM--', value: '' },
            { label: 'Rs/Bag', value: 'Rs/Bag' },
            { label: 'Rs/Kg', value: 'Rs/Kg' },
            { label: 'Rs/Tonne', value: 'Rs/Tonne' }
        ];
    } else if (this.sectionType === 'Nano Fertilizer') {
        return [
            { label: '--Select UOM--', value: '' },
            { label: 'Rs/ml', value: 'Rs/ml' },
            { label: 'Rs/Bottle', value: 'Rs/Bottle' },
             { label: 'Rs/Litre', value: 'Rs/Litre' }
        ];
    }
    
}

@api
set records(value) {
this._rows = value.map((item, index) => {
    const recordId = item.Id; 
    const usageData = item.usage || {};

    if (this.draftValues[recordId]) {
        Object.assign(usageData, this.draftValues[recordId]);
    }
    
    return {
        ...item,
        serialNumber: index + 1,
        consumptionQuantity: usageData.Consumption_Quantity__c,
        consumptionUOM: usageData.Consumption_UOM__c || '',
        mrpQuantity: usageData.MRP_Quantity__c,
        mrpUOM: usageData.MRP_UOM__c || '',
        currentStock: usageData.Current_Stock__c,
        currentStockUOM: usageData.Current_Stock_UOM__c || '',
        dealerMargin: usageData.Dealer_Margin_Quantity__c,
        marginUOM: usageData.Margin_UOM__c || '',
        annualTradedVol: usageData.Annual_Traded_Vol_Kg_Quantity__c||'',
        feedback: usageData.Feedback__c || '',
        annualTradedUOM: usageData.Annual_Traded_UOM__c || '',
        stockUomOptions: []
    };
});
this.totalPages = Math.ceil(this._rows.length / PAGE_SIZE);
this.initializePageCache();
this.updateStockUomOptions();
this.updatePagedRows();
}

get records() {
    return this._rows;
}

initializePageCache() {
    this.pageDataCache = {};
    this.currentPageValues = {};
    for (let i = 1; i <= this.totalPages; i++) {
        this.pageDataCache[i] = {};
    }
}
updateStockUomOptions() {
this._rows = this._rows.map(row => {
    let options;
    if (row.Type__c === 'Secondary/Micronutrients') {
        options = this.allStockUomOptions.filter(o => o.value === '' || ['Kg/ha', 'Kg/acre'].includes(o.value));
    } else if (row.Type__c === 'Nano Fertilizer') {
        options = this.allStockUomOptions.filter(o => o.value === '' || ['ml/ha', 'ml/acre'].includes(o.value));
    } else {
        options = this.allStockUomOptions;
    }
    return { ...row, stockUomOptions: options };
});
this.updatePagedRows();
}

updatePagedRows() {

    this.cacheCurrentPageValues();
    const start = (this.currentPage - 1) * PAGE_SIZE;
    const end = start + PAGE_SIZE;
    const pageSlice = this._rows.slice(start, end);
    this.pagedRows = pageSlice.map(row => {
    const draft = this.draftValues[row.Id] || {};
    return { ...row, ...draft };
});

    this.loadPageValues(this.currentPage);
}

cacheCurrentPageValues() {
    const inputs = this.template.querySelectorAll('lightning-input, lightning-select');
    const pageCache = {};
    
    inputs.forEach(input => {
        const id = input.dataset.id;
        const field = input.dataset.field;
        const value = input.value;
        
        if (id && field) {
            if (!pageCache[id]) {
                pageCache[id] = {};
            }
            pageCache[id][field] = value;

            if (!this.draftValues[id]) {
                this.draftValues[id] = {};
            }
            this.draftValues[id][field] = value;
        }
    });
    
    this.pageDataCache[this.currentPage] = pageCache;
    this.currentPageValues = {...pageCache};
}

loadPageValues(pageNumber) {
    if (this.pageDataCache[pageNumber]) {
        this.currentPageValues = {...this.pageDataCache[pageNumber]};
    } else {
        this.currentPageValues = {};
    }

    this.pagedRows = this.pagedRows.map(row => {
        const cachedValues = this.currentPageValues[row.Id] || {};
        return { ...row, ...cachedValues };
    });
}

handlePrev() {
    if (this.currentPage > 1) {
        this.currentPage--;
        this.updatePagedRows();
    }
}

handleNext() {
    if (this.currentPage < this.totalPages) {
        this.currentPage++;
        this.updatePagedRows();
    }
}
handleInputChange(event) {
try {
    const target = event?.target;
    if (!target) return;
    
    const id = target?.dataset?.id;
    const field = target?.dataset?.field;
    const value = target?.value;
    
    if (id && field) {
        this.updateDraftValues(id, field, value);
    }
} catch (error) {
    console.error('Input change error:', error);
}
}

handleComboboxChange(event) {
try {
    const target = event?.target;
    if (!target) return;
    
    const id = target?.dataset?.id;
    const field = target?.dataset?.field;
    const value = event?.detail?.value;
    
    if (id && field) {
        this.updateDraftValues(id, field, value);
    }
} catch (error) {
    console.error('Combobox change error:', error);
}
}


updateDraftValues(id, field, value) {
    if (!this.draftValues[id]) {
        this.draftValues[id] = {};
    }
    this.draftValues[id][field] = value;

    if (!this.currentPageValues[id]) {
        this.currentPageValues[id] = {};
    }
    this.currentPageValues[id][field] = value;

    const row = this._rows.find(r => r.Id === id);
    if (row) {
        const mergedData = {
        ...row,
        ...(this.draftValues[id] || {})
    };

    this.validateFieldPair(mergedData, id, 'consumptionQuantity', 'consumptionUOM');
    this.validateFieldPair(mergedData, id, 'mrpQuantity', 'mrpUOM');
    this.validateFieldPair(mergedData, id, 'currentStock', 'currentStockUOM');
    this.validateFieldPair(mergedData, id, 'dealerMargin', 'marginUOM');

}
    this.dispatchEvent(new CustomEvent('fieldchange', {
        detail: { 
            id, 
            field: this.fieldMappings[field] || field, 
            value 
        }
    }));
}


validateFieldPair(rowData, rowId, quantityField, uomField) {
const hasQuantity = rowData[quantityField] !== null && rowData[quantityField] !== '';
const missingUOM = !rowData[uomField] || rowData[uomField] === '';

const uomInput = this.template.querySelector(`[data-id="${rowId}"][data-field="${uomField}"]`);

if (uomInput) {
    if (hasQuantity && missingUOM) {
        uomInput.setCustomValidity('Please select UOM');
        uomInput.reportValidity();
        this.addValidationError(rowId, uomField, 'UOM is required');
    } else {
        uomInput.setCustomValidity('');
        uomInput.reportValidity();
        this.removeValidationError(rowId, uomField);
    }
}
}

addValidationError(rowId, field, message) {
if (!this.validationErrors[rowId]) {
    this.validationErrors[rowId] = {};
}
this.validationErrors[rowId][field] = message;
this.validationErrors = {...this.validationErrors};
}

removeValidationError(rowId, field) {
if (this.validationErrors[rowId] && this.validationErrors[rowId][field]) {
    delete this.validationErrors[rowId][field];
    if (Object.keys(this.validationErrors[rowId]).length === 0) {
        delete this.validationErrors[rowId];
    }
    this.validationErrors = {...this.validationErrors};
}
}

getFieldLabel(field) {
const labels = {
    'consumptionUOM': 'Consumption UOM',
    'mrpUOM': 'MRP UOM',
    'currentStockUOM': 'Current Stock UOM',
    'marginUOM': 'Dealer Margin UOM'
};
return labels[field] || field;
}

getError(rowId, field) {
return this.validationErrors[rowId] && this.validationErrors[rowId][field];
}

showFieldError(id, field, message) {
const selector = `[data-id="${id}"][data-field="${field}"]`;
const input = this.template.querySelector(selector);
if (input) {
    input.setCustomValidity(message);
    input.reportValidity();
}
}

clearFieldError(id, field) {
const selector = `[data-id="${id}"][data-field="${field}"]`;
const input = this.template.querySelector(selector);
if (input) {
    input.setCustomValidity('');
    input.reportValidity();
}
}
mapToApiFieldName(componentField) {
    const fieldMap = {
        consumptionQuantity: 'Consumption_Quantity__c',
        consumptionUOM: 'Consumption_UOM__c',
        mrpQuantity: 'MRP_Quantity__c',
        mrpUOM: 'MRP_UOM__c',
        currentStock: 'Current_Stock__c',
        currentStockUOM: 'Current_Stock_UOM__c',
        dealerMargin: 'Dealer_Margin_Quantity__c',
        marginUOM: 'Margin_UOM__c',
        annualTradedVol: 'Annual_Traded_Vol_Kg_Quantity__c',
        annualTradedUOM: 'Annual_Traded_UOM__c', 
        feedback: 'Feedback__c'
    };
    return fieldMap[componentField] || componentField;
}

@api
    getChangedRecords() {
    return Object.keys(this.draftValues)
        .filter(id => {
            const draft = this.draftValues[id];
            return Object.keys(draft).some(k => k !== 'Id' && draft[k] !== null && draft[k] !== '');
        })
        .map(id => {
            const record = { Id: id };
            Object.keys(this.draftValues[id]).forEach(field => {
                if (this.fieldMappings[field]) {
                    record[this.fieldMappings[field]] = this.draftValues[id][field];
                }
            });
            return record;
        });
}

@api
validateInputs() {
    let isValid = true;
    this.validationErrors = {};
    this._rows.forEach(row => {
        const mergedData = {
            ...row,
            ...(this.draftValues[row.Id] || {})
        };
    if (mergedData.consumptionQuantity && !mergedData.consumptionUOM) {
        isValid = false;
        this.addValidationError(row.Id, 'consumptionUOM', 'Consumption UOM is required');
    }

    if (mergedData.mrpQuantity && !mergedData.mrpUOM) {
        isValid = false;
        this.addValidationError(row.Id, 'mrpUOM', 'MRP UOM is required');
    }

    if (mergedData.currentStock && !mergedData.currentStockUOM) {
        isValid = false;
        this.addValidationError(row.Id, 'currentStockUOM', 'Current Stock UOM is required');
    }

    if (mergedData.dealerMargin && !mergedData.marginUOM) {
        isValid = false;
        this.addValidationError(row.Id, 'marginUOM', 'Dealer Margin UOM is required');
    }
});
this.updatePagedRows();

    return isValid;
}
}