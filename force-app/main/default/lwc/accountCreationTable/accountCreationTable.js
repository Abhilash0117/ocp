import { LightningElement, track, api,wire } from 'lwc';
import createAccountRecords from '@salesforce/apex/AccountCreationTable_Controller.createAccountRecords';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import ACCOUNT_OBJECT from '@salesforce/schema/Account';
import CITY_FIELD from '@salesforce/schema/Account.City__c';
import STATE_FIELD from '@salesforce/schema/Account.BillingStateCode';
import DISTRICT_FIELD from '@salesforce/schema/Account.District__c';
import { getObjectInfo,getPicklistValues  } from 'lightning/uiObjectInfoApi';

export default class AccountCreationTable extends LightningElement {

    @api visitId;

    @track landholdingOptions = [
        { label: '0-1.00 ha : Marginal Farmers', value: '0-1.00 ha : Marginal Farmers' },
        { label: '1.01-2 ha : Small Farmers', value: '1.01-2 ha : Small Farmers' },
        { label: '2.01-10.00 ha : Medium Farmers', value: '2.01-10.00 ha : Medium Farmers' },
        { label: '>10.01 ha : Large Farmers', value: '>10.01 ha : Large Farmers' }
    ];
    @track accountRows = [
    {
        key: 0,
        sNo: 1,
        name: '',
        phone: '',
        district: '',
        landholding: '',
        market: '',
        retailers: '',
        billingStreet: '',
        city: '',
        postalCode: '',
        state: ''
    }
];

@track cityOptions = [];
@track stateOptions = [];
@track districtOptions = [];


    rowIndex = 1;

    @api 
    addRowFromParent() {
        debugger;
        this.addAccountRow();
    }

    @api
    resetFormFromParent() {
        this.resetRows();
    }


     @api
    saveRecordsFromParent() {
        debugger;
        return new Promise((resolve, reject) => {
            this.saveAccounts(resolve, reject);
        });
    }

    @wire(getObjectInfo, { objectApiName: ACCOUNT_OBJECT })
objectInfo;


@wire(getPicklistValues, {
    recordTypeId: '$objectInfo.data.defaultRecordTypeId',
    fieldApiName: CITY_FIELD
})
wiredCityPicklist({ data, error }) {
    if (data) this.cityOptions = data.values;
}

@wire(getPicklistValues, {
    recordTypeId: '$objectInfo.data.defaultRecordTypeId',
    fieldApiName: STATE_FIELD
})
wiredStatePicklist({ data, error }) {
    if (data) this.stateOptions = data.values;

    console.log('stateOptions:', JSON.stringify(this.stateOptions));

}
@wire(getPicklistValues, {
    recordTypeId: '$objectInfo.data.defaultRecordTypeId',
    fieldApiName: DISTRICT_FIELD
})
wiredDistrictPicklist({ data, error }) {
    if (data) {
        this.districtOptions = data.values;
        console.log('districtOptions:', JSON.stringify(this.districtOptions));
    } else if (error) {
        console.error('Error fetching district picklist:', error);
    }
}

    addAccountRow() {
        debugger

        const lastRowIndex = this.accountRows.length - 1;
        const lastRow = this.accountRows[lastRowIndex];

        const requiredFields = [
        'name', 'phone', 'landholding',
        'market', 'retailers'
       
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


    const newSerialNum = this.accountRows.length + 1; 
    this.accountRows = [
        ...this.accountRows,
        {
            key: this.rowIndex++,
             sNo: newSerialNum,
            name: '',
            phone: '',
            district: '',
            landholding: '',
            market: '',
            retailers: '',
            billingStreet: '',
            city: '',
            postalCode: '',
            state: ''
        }
    ];
}


    handleChange(event) {
        debugger;
        const index = event.target.dataset.index;
        const field = event.target.dataset.field;
        this.accountRows[index][field] = event.target.value;
        console.log('Selected Value ', event.target.value);
    }

    allowOnlyDigits(event) {
        const charCode = event.which ? event.which : event.keyCode;
        if (charCode < 48 || charCode > 57) {
            event.preventDefault();
        }
    }


    async saveAccounts(resolve, reject) {
        debugger

        if (!this.hasValidData()) {
        reject?.(new Error('Please fill all the fields in the retailer.'));
        return;
}
        try {
            debugger
           
            const invalidPhones = this.accountRows.filter(row => !/^\d{10}$/.test(row.phone));
            if (invalidPhones.length > 0) {
                this.showToast('Error', 'Each phone number must be exactly 10 digits.', 'error');
                reject?.(new Error('Validation Error: Invalid phone number'));
                return;
            }

            const invalidRetailers = this.accountRows.filter(row => {
                const retailers = parseFloat(row.retailers);
                return isNaN(retailers) || retailers < 0;
            });
            if (invalidRetailers.length > 0) {
                this.showToast('Error', 'No Of Retailers Connect must be a non-negative number.', 'error');
                reject?.(new Error('Validation Error: Invalid retailer count'));
                return;
            }

            const invalidPostalCodes = this.accountRows.filter(row => {
                const postal = row.postalCode?.trim();
                return postal && !/^\d{6}$/.test(postal);
            });
            if (invalidPostalCodes.length > 0) {
                this.showToast('Error', 'Postal Code must be exactly 6 digits.', 'error');
                return; 
            }

            const accountsToSave = this.accountRows.map(row => ({ ...row }));
            console.log('accountsToSave', JSON.stringify(accountsToSave));
            console.log('visitId ==>', this.visitId);
            // const accountsToSave = this.accountRows.map(row => ({');
            await createAccountRecords({ accounts: accountsToSave, visitId: this.visitId });

            this.showToast('Success', 'Accounts created successfully.', 'success');
            this.resetRows();
            resolve?.();
        } catch (error) {
          //  this.showToast('Error creating accounts', error.body?.message || error.message, 'error');
           this.showToast(
            'Error',
            error.body?.message || error.message,
            'error'
            );
            reject?.(error);
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }

    handleDeleteRow(event) {
        const index = parseInt(event.target.dataset.index, 10);
        if (index === 0) {
            this.accountRows[0] = { key: 0, sNo: 1, name: '', phone: '', landholding: '', market: '', retailers: '' };
        } else {
            this.accountRows.splice(index, 1);
            this.accountRows = [...this.accountRows];
            this.recalcSerials();
        }
    }

    resetRows() {
        this.accountRows = [
            { key: 0, name: '', phone: '', landholding: '', market: '', retailers: '' }
        ];
        this.rowIndex = 1;
    }


    @api
hasEmptyRows() {
    return this.accountRows.slice(1).some(row => {
        const requiredFields = [
            'name', 'phone', 'landholding',
            'market', 'retailers'
           
        ];

        const allRequiredEmpty = requiredFields.every(field => {
            const value = row[field];
            return !value || String(value).trim() === '';
        });

        return allRequiredEmpty;
    });
}


recalcSerials() {
    this.accountRows = this.accountRows.map((row, idx) => {
        return { ...row, sNo: idx + 1 };
    });
}


    

@api
hasValidData() {
    if (!this.accountRows || this.accountRows.length === 0) return false;

    let isAnyFieldFilled = false;

    for (let row of this.accountRows) {
        const {
            name, phone,  landholding,
            market, retailers
        } = row;

        
        if (
            name?.trim() || phone?.trim() || landholding?.trim() || market?.trim() || retailers?.toString().trim() 
           
        ) {
            isAnyFieldFilled = true;

            
            const isRowValid =
                name?.trim() &&
                /^\d{10}$/.test(phone) &&
                landholding?.trim() &&
                market?.trim() &&
                retailers !== '' && retailers !== null &&
                !isNaN(retailers) && parseFloat(retailers) >= 0 
               

            if (!isRowValid) {
                this.showToast('Error', 'Please fill all the fields in the retailer.', 'error');
                return false;
            }
        }
    }

    
    if (!isAnyFieldFilled) {
        return false;
    }

    
    const phoneCounts = {};
    for (let row of this.accountRows) {
        const phone = row.phone?.trim();
        if (phone) {
            phoneCounts[phone] = (phoneCounts[phone] || 0) + 1;
        }
    }

    const hasDuplicatePhone = Object.values(phoneCounts).some(count => count > 1);
    if (hasDuplicatePhone) {
        this.showToast('Error', 'Duplicate phone numbers are not allowed.', 'error');
        return false;
    }

    return true;
}

@api
hasAnyData() {
    return this.accountRows.some(row => {
        return row.name?.trim() || row.phone?.trim() || row.landholding?.trim() || row.market?.trim() || row.retailers?.toString().trim();
    });
}



}