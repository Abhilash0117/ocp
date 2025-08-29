import { LightningElement, api, track } from 'lwc';
import checkoutVisit from '@salesforce/apex/VisitController.checkoutVisitForFarmerRetailer';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class CheckoutForFarmerRetailer extends LightningElement {
    @api recordId;        // Farmer__c or Account Id from Quick Action
    @track isLoading = false;

    connectedCallback() {
        this.doCheckout();
    }

    async doCheckout() {
        this.isLoading = true;

        try {
            const position = await this.getGeolocation();

            await checkoutVisit({
                recordId: this.recordId,
                latitude: position.coords.latitude,
                longitude: position.coords.longitude
            });

            this.showToast('Success', 'Checked out successfully!', 'success');
            this.closeQuickAction(true);
            setTimeout(() => {
                window.location.reload();
            }, 400);

        } catch (error) {
            this.isLoading = false;

            const errorMsg = error?.body?.message || error.message || 'Unknown error';
            console.error('Error during checkout:', errorMsg);

            if (errorMsg.includes('Already punched out')) {
                this.showToast('Warning', errorMsg, 'warning');
            } else if (errorMsg.includes('No open Visit found')) {
                this.showToast('Info', errorMsg, 'info');
            } else {
                this.showToast('Error', errorMsg, 'error');
            }

            this.closeQuickAction(false);
        }
    }

    getGeolocation() {
        return new Promise((resolve, reject) => {
            if (navigator.geolocation) {
                navigator.geolocation.getCurrentPosition(
                    position => resolve(position),
                    error => reject(new Error(this.getGeoLocationError(error))),
                    { timeout: 10000 }
                );
            } else {
                reject(new Error('Geolocation is not supported by this browser.'));
            }
        });
    }

    getGeoLocationError(error) {
        switch (error.code) {
            case error.PERMISSION_DENIED:
                return 'User denied the request for geolocation.';
            case error.POSITION_UNAVAILABLE:
                return 'Location information is unavailable.';
            case error.TIMEOUT:
                return 'The request to get location timed out.';
            default:
                return error.message;
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title,
            message,
            variant,
            mode: 'dismissible'
        }));
    }

    closeQuickAction(closed) {
        this.dispatchEvent(new CloseActionScreenEvent());

        this.dispatchEvent(new CustomEvent('closequickaction', {
            detail: { isclosed: closed },
            bubbles: true,
            composed: true
        }));
    }
}