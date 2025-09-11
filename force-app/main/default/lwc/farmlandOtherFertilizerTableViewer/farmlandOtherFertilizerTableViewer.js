import { LightningElement, track,api,wire } from 'lwc';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { CurrentPageReference } from 'lightning/navigation';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import FERTILIZER_USAGE_OBJECT from '@salesforce/schema/Fertilizer_Usage__c';
import CONSUMPTION_UOM_FIELD from '@salesforce/schema/Fertilizer_Usage__c.Consumption_UOM__c';
import MRP_UOM_FIELD from '@salesforce/schema/Fertilizer_Usage__c.MRP_UOM__c';
import MARGIN_UOM_FIELD from '@salesforce/schema/Fertilizer_Usage__c.Margin_UOM__c';
import ANNUAL_TRADED_UOM_FIELD from '@salesforce/schema/Fertilizer_Usage__c.Annual_Traded_UOM__c';
import CURRENT_STOCK_UOM_FIELD from '@salesforce/schema/Fertilizer_Usage__c.Current_Stock_UOM__c';

export default class farmlandOtherFertilizerTableViewer extends LightningElement {
@api recordId;
//@track annualTradedUomOptions =[];
@track consumptionUOMOptions = [];
@track mrpUomOptions = [];
@track marginUOMOptions = [];
@track annualTradedUomOptions = [];
@track currentStockUomOptions = [];
@track isAccountPage = false;

@track rows = [
    {
        id: 1,
       // serialNumber: 1,
        fertilizerType: '',       
        fertilizerName: '',        
        consumptionQty: null,      
        consumptionUOM: '',        
        mrpQty: null,             
        mrpUOM: '', 
        currentStock:'',
        currentStockUOM: '',
        marginQty:'',
        annualVol:'',
        marginUOM:'',
        annualTradedUOM: '' ,              
        feedback: ''
                    
    }
];

get rowsWithSerial() {
    return this.rows.map((row, i) => {
        return { ...row, serialNumber: i + 1 };
    });
}


 connectedCallback() {
        if (this.recordId) {
            this.isAccountPage = true; 
        }
    }

//@track annualTradedUomOptions = [];

@wire(getObjectInfo, { objectApiName: FERTILIZER_USAGE_OBJECT })
objectInfo;

@wire(getPicklistValues, { 
recordTypeId: '$objectInfo.data.defaultRecordTypeId', 
fieldApiName: ANNUAL_TRADED_UOM_FIELD 
})
wiredPicklistValues({ error, data }) {
if (data) {
    
    this.annualTradedUomOptions = Object.keys(data.values).map(key => ({
        label: data.values[key].label,
        value: data.values[key].value
    }));

    
    this.annualTradedUomOptions.unshift({ label: '--Select a Value--', value: '' });

    console.log('Annual Traded UOM Options:', this.annualTradedUomOptions);
} else if (error) {
    console.error('Error fetching picklist values:', error);
}
}

@api
getOtherFertilizerData() {
    const validRows = this.rows.filter(row => row.fertilizerType && row.fertilizerType.trim() !== '');
    console.log('Sending valid rows to parent:', JSON.stringify(validRows, null, 2));
    return validRows;
}

fertilizerTypeOptions = [
    { label: '--Select a Value--', value: '' },
    { label: 'Primary Fertilizer', value: 'Primary' },
    { label: 'Secondary/Micronutrients', value: 'Secondary' },
    { label: 'Biofertilizer', value: 'Bio' },
    { label: 'Other', value: 'Other' }
];


// Consumption UOM
@wire(getPicklistValues, {
    recordTypeId: '$objectInfo.data.defaultRecordTypeId',
    fieldApiName: CONSUMPTION_UOM_FIELD
})
wiredConsumptionUOM({ data, error }) {
    if (data) {
        this.consumptionUOMOptions = [
            { label: '--Select UOM--', value: '' },
            ...data.values
        ];
    } else if (error) {
        console.error('Error loading Consumption UOM:', error);
    }
}

// MRP UOM
@wire(getPicklistValues, {
    recordTypeId: '$objectInfo.data.defaultRecordTypeId',
    fieldApiName: MRP_UOM_FIELD
})
wiredMRPUOM({ data, error }) {
    if (data) {
        this.mrpUomOptions = [
            { label: '--Select UOM--', value: '' },
            ...data.values
        ];
    } else if (error) {
        console.error('Error loading MRP UOM:', error);
    }
}

// Margin UOM
@wire(getPicklistValues, {
    recordTypeId: '$objectInfo.data.defaultRecordTypeId',
    fieldApiName: MARGIN_UOM_FIELD
})
wiredMarginUOM({ data, error }) {
    if (data) {
        this.marginUOMOptions = [
            { label: '--Select UOM--', value: '' },
            ...data.values
        ];
    } else if (error) {
        console.error('Error loading Margin UOM:', error);
    }
}


// Current Stock UOM
@wire(getPicklistValues, {
    recordTypeId: '$objectInfo.data.defaultRecordTypeId',
    fieldApiName: CURRENT_STOCK_UOM_FIELD
})
wiredCurrentStockUOM({ data, error }) {
    if (data) {
        this.currentStockUomOptions = [
            { label: '--Select UOM--', value: '' },
            ...data.values
        ];
    } else if (error) {
        console.error('Error loading Current Stock UOM:', error);
    }
}

// uomOptions = [
//     { label: '--Select a Value--', value: '' },
//     { label: 'kg/acre', value: 'kg/acre' },
//     { label: 'kg/ha', value: 'kg/ha' }
   
// ];

// mrpUomOptions = [
//     { label: '--Select a Value--', value: '' },
//     { label: 'Rs/Bag', value: 'Rs/Bag' },
//     { label: 'Rs/Kg', value: 'Rs/Bag' },
//     { label: 'Rs/Tonne', value: 'Rs/Tonne' }
// ];
// marginUOMOptions=[
//     { label: '--Select a Value--', value: '' },
//     { label: 'Rs/Kg', value: 'Rs/Kg' },
//     { label: 'Rs/Bag', value: 'Rs/Bag' },
//     { label: 'Rs/Tonne', value: 'Rs/Tonne' }
    
// ];
// currentStockUomOptions=[
//      { label: '--Select a Value--', value: '' },
//     { label: 'Bag', value: 'Bag' },
//     { label: 'Tonne', value: 'Tonne' },
//     { label: 'Kg', value: 'Kg' },
    
// ];



handleChange(event) {
    debugger;
    const rowId = parseInt(event.target.dataset.id, 10);
    const field = event.target.dataset.field;
    const value = event.target.value;

    this.rows = this.rows.map(row => 
        row.id === rowId ? { ...row, [field]: value } : row
    );

    console.log('Updated Rows:', JSON.stringify(this.rows, null, 2));
}


handleAddRow() {
    const newRow = {
        id: Date.now(),
       // serialNumber: this.rows.length + 1,
        fertilizerType: '',
        fertilizerName: '',
        consumptionQty: '',
        consumptionUOM: '',
        mrpQty: '',
        mrpUOM: '',
        feedback: '',
        currentStock:'',
        currentStockUOM:'',
        marginQty:'',
        annualVol:'',
        marginUOM:'',
        annualTradedUOM:''
    };
    this.rows = [...this.rows, newRow];
}

handleDeleteRow() {
    if (this.rows.length > 1) {
        this.rows = this.rows.slice(0, -1); 
       // this.rows = this.rows.map((row, i) => ({ ...row, serialNumber: i + 1 }));
    }
}

}