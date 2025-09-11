import { LightningElement, api, wire, track } from 'lwc';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import FERTILIZER_USAGE_OBJECT from '@salesforce/schema/Fertilizer_Usage__c';
import CONSUMPTION_UOM_FIELD from '@salesforce/schema/Fertilizer_Usage__c.Consumption_UOM__c';
import MRP_UOM_FIELD from '@salesforce/schema/Fertilizer_Usage__c.MRP_UOM__c';
import MARGIN_UOM_FIELD from '@salesforce/schema/Fertilizer_Usage__c.Margin_UOM__c';
import ANNUAL_TRADED_UOM_FIELD from '@salesforce/schema/Fertilizer_Usage__c.Annual_Traded_UOM__c';
import { createRecord } from 'lightning/uiRecordApi';

const PAGE_SIZE = 10;
const cloneDeep = (obj) => JSON.parse(JSON.stringify(obj));

export default class FertilizerTableViewer extends LightningElement {
@track annualTradedUomOptions = [];
@track _records = [];
@track uomOptions = [];
@track mrpUomOptions  = [];
@track tableTitle = 'Fertilizer Usage Data';
@track draftValues = {};
currentPage = 1;
isMobile = false;
@track pageDataCache = {};
@track currentPageValues = {};
@track validationErrors = {};


fieldMappings = {
    'Consumption_Quantity__c': 'consumptionQty',
    'MRP_Quantity__c': 'mrpQty', 
    'Dealer_Margin_Quantity__c': 'marginQty',
    'Annual_Traded_Vol_Kg_Quantity__c': 'annualVol',
    'Current_Stock__c': 'currentStock',
    'Consumption_UOM__c': 'consumptionUOM',
    'MRP_UOM__c': 'mrpUOM',
    'Margin_UOM__c': 'marginUOM',
    'Feedback__c': 'feedback',
    'Annual_Traded_UOM__c': 'annualTradedUOM'
};


@wire(getPicklistValues, {
    recordTypeId: '$objectInfo.data.defaultRecordTypeId',
    fieldApiName: ANNUAL_TRADED_UOM_FIELD
})
wiredAnnualTradedUOM({ error, data }) {
    if (data) {
        console.debug('[wiredAnnualTradedUOM] Received data', data.values);
        this.annualTradedUomOptions = [
            { label: '--Select UOM--', value: '' },
            ...data.values.map(v => ({ label: v.label, value: v.value }))
        ];
    } else if (error) {
        console.error('[wiredAnnualTradedUOM] Error:', error);
    }
}

getMappedProperty(fieldApiName) {
    return this.fieldMappings[fieldApiName] || fieldApiName;
}

getUsageValue(item, field) {
    console.debug('[getUsageValue]', {itemId: item.Id, field, value: item.usage?.[field]});
    return item.usage ? item.usage[field] : null;
}

getEffectiveValue(id, field, defaultValue) {
    console.debug('[getEffectiveValue] Checking value for', {id, field, defaultValue});
    
    if (this.currentPageValues[id]?.[field] !== undefined) {
        console.debug('[getEffectiveValue] Returning currentPage value:', this.currentPageValues[id][field]);
        return this.currentPageValues[id][field];
    }
    
    if (this.draftValues[id]?.[field] !== undefined) {
        console.debug('[getEffectiveValue] Returning draft value:', this.draftValues[id][field]);
        return this.draftValues[id][field];
    }
    
    const record = this._records.find(r => r.Id === id);
    if (record?.usage?.[field] !== undefined) {
        console.debug('[getEffectiveValue] Returning original value:', record.usage[field]);
        return record.usage[field];
    }
    
    console.debug('[getEffectiveValue] Returning default value:', defaultValue);
    return defaultValue;
}

connectedCallback() {
    console.debug('[connectedCallback] Component initialized');
    this.handleResize();
    window.addEventListener('resize', this.handleResize.bind(this));
}

disconnectedCallback() {
    console.debug('[disconnectedCallback] Component destroyed'); 
    window.removeEventListener('resize', this.handleResize.bind(this));
}

handleResize() {
    this.isMobile = window.innerWidth <= 768;
    console.debug('[handleResize] isMobile:', this.isMobile);
    this.setDataLabels();
}

@api
set records(value) { 
    debugger;
    console.debug('[set records] Raw input:', JSON.parse(JSON.stringify(value)));
    const newRecords = Array.isArray(value) ? cloneDeep(value) : [];
    const preservedDrafts = this.draftValues ? {...this.draftValues} : {};
    
    this._records = newRecords.map((item, index) => {
        const recordId = item.Id;
        let usageData = item.usage || {};
        
        console.debug(`[set records] Processing record ${recordId} at index ${index}`);
        
        if (preservedDrafts[recordId]) {
            console.debug(`[set records] Applying drafts for ${recordId}`, preservedDrafts[recordId]);
            usageData = {
                ...usageData,
                ...preservedDrafts[recordId]
            };
        }

    const getValue = (field) => {
        if (preservedDrafts[recordId]?.[field] !== undefined) {
            return preservedDrafts[recordId][field];
        }
        if (usageData[field] !== undefined && usageData[field] !== null) {
            return usageData[field];
        }
        if (field.endsWith('UOM__c')) {
            return '';
        }

        return null;
    };
        

    const mappedRecord = {
        ...item,
        serialNumber: index + 1,
        consumptionQty: getValue('Consumption_Quantity__c'),
        consumptionUOM: getValue('Consumption_UOM__c'),
        mrpQty: getValue('MRP_Quantity__c'),
        mrpUOM: getValue('MRP_UOM__c'),
        marginQty: getValue('Dealer_Margin_Quantity__c'),
        marginUOM: getValue('Margin_UOM__c'),
        annualVol: getValue('Annual_Traded_Vol_Kg_Quantity__c'),
        currentStock: getValue('Current_Stock__c'),
        feedback: getValue('Feedback__c'),
        annualTradedUOM: getValue('Annual_Traded_UOM__c'),
        usage: usageData 
    };  
        console.debug(`[set records] Mapped record ${recordId}:`, JSON.parse(JSON.stringify(mappedRecord)));
        return mappedRecord;
    });
    
    console.debug('[set records] Processed records:', JSON.parse(JSON.stringify(this._records)));
    this.currentPage = 1;
    this.initializePageCache();
    this.setDataLabels();
}

get records() {
    debugger;
    console.log('this._records==>'+this._records);
    return this._records;
}

initializePageCache() {
    console.debug('[initializePageCache] Initializing for', this.totalPages, 'pages');
    this.pageDataCache = {};
    this.currentPageValues = {};
    
    for (let i = 1; i <= this.totalPages; i++) {
        this.pageDataCache[i] = {};
    }
}

renderedCallback() {
    this.setDataLabels();
}

setDataLabels() {
    if (this.isMobile && this._records.length > 0) {
        requestAnimationFrame(() => {
            const cells = this.template.querySelectorAll('td');
            const headers = this.template.querySelectorAll('th');
            
            if (cells.length > 0 && headers.length > 0) {
                cells.forEach((cell, index) => {
                    const headerIndex = index % headers.length;
                    const headerText = headers[headerIndex].textContent;
                    cell.setAttribute('data-label', headerText);
                });
            }
        });
    }
}

@api
set title(value) {
    this.tableTitle = value || 'Fertilizer Usage Data';
}

get title() {
    return this.tableTitle;
}

get totalPages() {
    return Math.ceil(this._records.length / PAGE_SIZE);
}

get paginatedRecords() {
    const start = (this.currentPage - 1) * PAGE_SIZE;
    const end = start + PAGE_SIZE;

    console.log(
        ` Paginating records: page=${this.currentPage}, start=${start}, end=${end}`
    );
    console.log(' All records (_records):', JSON.stringify(this._records, null, 2));

    const paginated = this._records.slice(start, end);
    console.log(' Paginated Records:', JSON.stringify(paginated, null, 2));

    return paginated;
}


get isFirstPage() {
    return this.currentPage <= 1;
}

get isLastPage() {
    return this.currentPage >= this.totalPages;
}

handleNext() {
    if (!this.isLastPage) {
        console.debug('[handleNext] Moving to page', this.currentPage + 1);
        this.cacheCurrentPageValues();
        this.currentPage += 1;
        this.loadPageValues(this.currentPage);
    }
}

handlePrevious() {
    if (!this.isFirstPage) {
        console.debug('[handlePrevious] Moving to page', this.currentPage - 1);
        this.cacheCurrentPageValues();
        this.currentPage -= 1;
        this.loadPageValues(this.currentPage);
    }
}

cacheCurrentPageValues() {
    console.debug('[cacheCurrentPageValues] Caching page', this.currentPage);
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
    console.debug('[cacheCurrentPageValues] Updated caches:', {
        pageDataCache: this.pageDataCache,
        currentPageValues: this.currentPageValues,
        draftValues: this.draftValues
    });
}

loadPageValues(pageNumber) {
    console.debug('[loadPageValues] Loading page', pageNumber);
    this.cacheCurrentPageValues();
    
    if (this.pageDataCache[pageNumber]) {
        console.debug('[loadPageValues] Found cached values');
        this.currentPageValues = {...this.pageDataCache[pageNumber]};
    } else {
        console.debug('[loadPageValues] No cache found, initializing empty');
        this.currentPageValues = {};
    }
    
    this.currentPage = pageNumber;
    this._records = [...this._records];
    console.debug('[loadPageValues] Loaded values:', this.currentPageValues);
}

@wire(getObjectInfo, { objectApiName: FERTILIZER_USAGE_OBJECT })
objectInfo;

@wire(getPicklistValues, {
    recordTypeId: '$objectInfo.data.defaultRecordTypeId',
    fieldApiName: CONSUMPTION_UOM_FIELD
})
wiredConsumptionUOM({ error, data }) {
    if (data) {
        console.debug('[wiredConsumptionUOM] Received data', data.values);
        this.processPicklistValues(data.values);
    } else if (error) {
        console.error('[wiredConsumptionUOM] Error:', error);
    }
}

@wire(getPicklistValues, {
    recordTypeId: '$objectInfo.data.defaultRecordTypeId',
    fieldApiName: MRP_UOM_FIELD
})
wiredMRPUOM({ error, data }) {
    if (data) {
        console.debug('[wiredMRPUOM] Received data', data.values);
        this.processPicklistValues(data.values);
    } else if (error) {
        console.error('[wiredMRPUOM] Error:', error);
    }
}

@wire(getPicklistValues, {
    recordTypeId: '$objectInfo.data.defaultRecordTypeId',
    fieldApiName: MARGIN_UOM_FIELD
})
wiredMarginUOM({ error, data }) {
    if (data) {
        console.debug('[wiredMarginUOM] Received data', data.values);
        this.processPicklistValues(data.values);
    } else if (error) {
        console.error('[wiredMarginUOM] Error:', error);
    }
}

processPicklistValues(newValues) {
    if (!Array.isArray(newValues)) {
        console.debug('[processPicklistValues] No values to process');
        return;
    }

    const mrpUOMs = new Set(['Rs/Bag', 'Rs/Kg', 'Rs/Tonne'].map(s => s.trim()));
    const consumptionUOMs = new Set(['Kg/Ha', 'Kg/Acre'].map(s => s.trim()));

    const baseOptions = [{ label: '--Select UOM--', value: '' }];

    this.uomOptions = [
        ...baseOptions,
        ...Array.from(consumptionUOMs).map(uom => ({ label: uom, value: uom }))
    ];

    const filteredMrpOptions = newValues
        .filter(v => v.value && mrpUOMs.has(v.value.trim()))
        .map(v => ({ label: v.label?.trim(), value: v.value.trim()}));

    this.mrpUomOptions = [...baseOptions, ...filteredMrpOptions];

const optionsSet = new Set();

newValues.forEach(value => {
    if (value && value.value) {
        optionsSet.add(value.value);
    }
});

this.uomOptions = [
    ...baseOptions,
    ...Array.from(optionsSet)
        .filter(Boolean)
        .map(value => ({
            label: value,
            value: value
        }))
        .sort((a, b) => a.label.localeCompare(b.label))
];

console.debug('[processPicklistValues] Updated uomOptions:', this.uomOptions);
}


handleFieldChange(event) {
    debugger;
const { id, field } = event.target.dataset;
const value = event.detail?.value ?? event.target.value;

if (!id || !field) return;

const recordIndex = this._records.findIndex(r => r.Id === id);
if (recordIndex >= 0) {
    const propName = this.getMappedProperty(field);
    this._records[recordIndex][propName] = value;

    if (!this.draftValues[id]) {
        this.draftValues[id] = {};
    }
    this.draftValues[id][field] = value;

    const fullUsage = this.extractUsageFields(this._records[recordIndex]);

    this.dispatchEvent(
        new CustomEvent('fieldchange', {
            detail: {
                id,
                field,
                value,
                usage: fullUsage 
            },
            bubbles: true,
            composed: true
        })
    );
}
}

extractUsageFields(record) {
return {
    MRP_Quantity__c: record.mrpQty ?? null,
    MRP_UOM__c: record.mrpUOM ?? '',
    Consumption_Quantity__c: record.consumptionQty ?? null,
    Consumption_UOM__c: record.consumptionUOM ?? '',
    Dealer_Margin_Quantity__c: record.marginQty ?? null,
    Margin_UOM__c: record.marginUOM ?? '',
    Annual_Traded_Vol_Kg_Quantity__c: record.annualVol ?? null,
    Current_Stock__c: record.currentStock ?? null,
    Feedback__c: record.feedback ?? null,
    Annual_Traded_UOM__c: record.annualTradedUOM ?? ''
    
    };
}


handleQuantityChange(event) {
    debugger;
    console.debug('[handleQuantityChange]', event.target.dataset);
    this.handleFieldChange(event);
    this.validateFieldPairs(event.target.dataset.id);
}

handleUOMChange(event) {
    debugger;
    console.debug('[handleUOMChange]', event.target.dataset);
    this.handleFieldChange(event);
    this.validateFieldPairs(event.target.dataset.id);   
}

handleFeedbackChange(event) {
    debugger;
    console.debug('[handleFeedbackChange]', event.target.dataset);
    this.handleFieldChange(event);
}
validateFieldPairs(recordId) {
const record = this._records.find(r => r.Id === recordId);
if (!record) return;

const mergedData = {
    ...record.usage,
    ...(this.draftValues[recordId] || {})
};

this.validateFieldPair(
    recordId,
    mergedData.Consumption_Quantity__c,
    'Consumption_Quantity__c',
    mergedData.Consumption_UOM__c,
    'Consumption_UOM__c',
    'Annual_Traded_UOM__c'
);

this.validateFieldPair(
    recordId,
    mergedData.MRP_Quantity__c,
    'MRP_Quantity__c',
    mergedData.MRP_UOM__c,
    'MRP_UOM__c'
);

this.validateFieldPair(
    recordId,
    mergedData.Dealer_Margin_Quantity__c,
    'Dealer_Margin_Quantity__c',
    mergedData.Margin_UOM__c,
    'Margin_UOM__c'
);
}

validateFieldPair(recordId, quantityValue, quantityField, uomValue, uomField) {
const hasQuantity = quantityValue !== null && quantityValue !== undefined && quantityValue !== '';
const missingUOM = !uomValue || uomValue === '';

const uomInput = this.template.querySelector(`[data-id="${recordId}"][data-field="${uomField}"]`);

if (uomInput) {
    if (hasQuantity && missingUOM) {
        uomInput.setCustomValidity('Please select UOM');
        uomInput.reportValidity();
        this.addValidationError(recordId, uomField, 'UOM is required');
    } else {
        uomInput.setCustomValidity('');
        uomInput.reportValidity();
        this.removeValidationError(recordId, uomField);
    }
}
}

addValidationError(recordId, field, message) {
if (!this.validationErrors[recordId]) {
    this.validationErrors[recordId] = {};
}
this.validationErrors[recordId][field] = message;
this.validationErrors = {...this.validationErrors};
}
removeValidationError(recordId, field) {
if (this.validationErrors[recordId] && this.validationErrors[recordId][field]) {
    delete this.validationErrors[recordId][field];
    if (Object.keys(this.validationErrors[recordId]).length === 0) {
        delete this.validationErrors[recordId];
    }
    this.validationErrors = {...this.validationErrors};
}
}
@api
validateInputs() {
console.debug('[validateInputs] Starting validation');
let isValid = true;

const allInputs = this.template.querySelectorAll('lightning-input, lightning-select');
allInputs.forEach(input => {
    input.setCustomValidity('');
    input.reportValidity();
});
this.validationErrors = {};

this._records.forEach(record => {
    const mergedData = {
        ...record.usage,
        ...(this.draftValues[record.Id] || {})
    };

    if (mergedData.Consumption_Quantity__c && !mergedData.Consumption_UOM__c) {
        isValid = false;
        this.addValidationError(record.Id, 'Consumption_UOM__c', 'Consumption UOM is required');
    }

    if (mergedData.MRP_Quantity__c && !mergedData.MRP_UOM__c) {
        isValid = false;
        this.addValidationError(record.Id, 'MRP_UOM__c', 'MRP UOM is required');
    }

    if (mergedData.Dealer_Margin_Quantity__c && !mergedData.Margin_UOM__c) {
        isValid = false;
        this.addValidationError(record.Id, 'Margin_UOM__c', 'Margin UOM is required');
    }
});


this.paginatedRecords.forEach(record => {
debugger;
console.log(' Processing Record:', JSON.stringify(record, null, 2));

if (this.validationErrors[record.Id]) {
    console.log(` Validation errors found for recordId=${record.Id}:`, 
        JSON.stringify(this.validationErrors[record.Id], null, 2)
    );

    Object.keys(this.validationErrors[record.Id]).forEach(field => {
        console.log(` Checking field "${field}" for recordId=${record.Id}`);

        const input = this.template.querySelector(
            `[data-id="${record.Id}"][data-field="${field}"]`
        );

        console.log('Queried input element:', input);

        if (input) {
            const errorMsg = this.validationErrors[record.Id][field];
            console.log(` Setting custom validity on field "${field}" →`, errorMsg);

            input.setCustomValidity(errorMsg);
            input.reportValidity();
        } else {
            console.warn(` No input found for recordId=${record.Id}, field=${field}`);
        }
    });
} else {
    console.log(` No validation errors for recordId=${record.Id}`);
}
});


    console.debug('[validateInputs] Validation result:', isValid);
    return isValid;
}
getError(id, field) {
    return this.validationErrors[id] && this.validationErrors[id][field];
}

@api
async handleSubmit() {
    console.debug('[handleSubmit] Starting submit process');
    try {
        const recordsToCreate = [];

        for (const recordId in this.draftValues) {
            const draft = this.draftValues[recordId];
            const original = this._records.find(r => r.Id === recordId);

            const hasValidData = Object.values(draft).some(
                value => value !== null && value !== undefined && value !== ''
            );

            if (hasValidData && original) {
                recordsToCreate.push({
                    apiName: FERTILIZER_USAGE_OBJECT.objectApiName,
                    fields: {
                        Fertilizer__c: original.fertilizer?.Id,
                        ...draft
                    }
                });
            }
        }

        if (recordsToCreate.length === 0) {
            console.debug('[handleSubmit] No valid data to submit');
            this.showToast('No Data', 'No valid data to submit', 'warning');
            return;
        }

        console.debug('[handleSubmit] Creating records:', recordsToCreate);
        const results = await Promise.all(recordsToCreate.map(record => createRecord(record)));
        
        console.debug('[handleSubmit] Creation results:', results);
        this.showToast('Success', `${results.length} records created successfully`, 'success');
        this.draftValues = {};

        this.dispatchEvent(
            new CustomEvent('submit', {
                detail: { createdRecords: results }
            })
        );
    } catch (error) {
        console.error('[handleSubmit] Error:', error);
        this.showToast('Error', 'Failed to create records', 'error');
    }
}

showToast(title, message, variant) {
    console.debug('[showToast]', {title, message, variant});
    this.dispatchEvent(
        new ShowToastEvent({
            title,
            message,
            variant
        })
    );
}
}