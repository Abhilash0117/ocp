import { LightningElement, track, api } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions'; 
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

export default class farmerAccountTabs extends NavigationMixin(LightningElement) {
    @track activeTab = 'farmers';
    @api recordId;

    handleTabChange(event) {
        console.log('Inside handleTabChange function');
    }

    handleActive(event) {
        const tab = event.target.value;
        console.log('Tab changed to======================>:', tab);
        this.activeTab = tab;
    }

    handleTabActive(event) {
        console.log('tabactive event triggered, value:', event.detail.value);
        this.activeTab = event.detail.value || 'farmers';
    }

    handleAddRow() {
        console.log('Add row triggered on tab:', this.activeTab);

        if (this.activeTab === 'farmers') {
            const farmerComp = this.template.querySelector('c-lead-creation-table');
            farmerComp?.addRowFromParent();
        } else if (this.activeTab === 'accounts') {
            const dealerComp = this.template.querySelector('c-account-creation-table');
            dealerComp?.addRowFromParent(); 
        }
    }

    handleCancel() {
        const closeEvent = new CustomEvent('close');
        this.dispatchEvent(closeEvent);
        this.dispatchEvent(new CloseActionScreenEvent());
    }

handleSave() {
    debugger;
    const farmerComp = this.template.querySelector('c-lead-creation-table');
    const dealerComp = this.template.querySelector('c-account-creation-table');

    const hasFarmerData = farmerComp?.hasValidData();
    const hasDealerData = dealerComp?.hasValidData();

    

    // if (!firstFarmerValid && !firstDealerValid) {
    //     this.dispatchEvent(new ShowToastEvent({
    //         title: 'Validation Error',
    //         message: 'Please fill at least the first farmer or retailer row',
    //         variant: 'error'
    //     }));
    //     return;
    // }

    console.log('hasFarmerData ==>', hasFarmerData);
    console.log('hasDealerData ==>', hasDealerData);

    const farmerHasEmptyRows = farmerComp?.hasEmptyRows();
    const dealerHasEmptyRows = dealerComp?.hasEmptyRows();

     if (farmerHasEmptyRows) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Validation Error',
            message: 'Remove Empty row from Farmers tab',
            variant: 'error'
        }));
        return;
    }

    if (dealerHasEmptyRows) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Validation Error',
            message: 'Remove Empty row from Retailers tab',
            variant: 'error'
        }));
        return;
    }

     if (!hasFarmerData && !hasDealerData) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Validation Error',
            message: 'Please fill at least one farmer or retailer without skipping any fields',
            variant: 'error'
        }));
        return;
    }


    let farmerHasError = false;
     let dealerHasError = false;

    if (farmerComp) {
        farmerHasError = !farmerComp.hasValidData();
    }

    if (dealerComp) {
        dealerHasError = !dealerComp.hasValidData();
    }

 
    
    let promises = [];
    if (hasFarmerData) {
        promises.push(farmerComp.saveRecordsFromParent());
    }
    if (hasDealerData) {
        promises.push(dealerComp.saveRecordsFromParent());
    }

    if (promises.length === 0) {
        return;
    }

    Promise.all(promises)
    .then(() => {
        this.handleCancel(); 
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.recordId,
                objectApiName: 'Visit__c',
                actionName: 'view'
            }
        });
    })
    .catch(error => {
        console.error('Save error:', error);
        this.dispatchEvent(new ShowToastEvent({
            title: 'Error',
           message: error?.body?.message || error?.message || ' ',
            variant: 'error'
        }));
    });
}




}