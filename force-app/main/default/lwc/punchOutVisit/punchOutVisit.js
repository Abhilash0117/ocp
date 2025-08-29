import { LightningElement, api, track } from 'lwc';
import checkoutVisit from '@salesforce/apex/VisitController.checkoutVisit'; // Update this if you create a new method accepting lat/lng
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class PunchOutVisit extends LightningElement {
    @api recordId;
    @track isLoading = true;

    connectedCallback() {
        // Wait a bit to make sure recordId is available
        setTimeout(() => {
            if (this.recordId) {
                this.performPunchOut();
            } else {
                this.showToast('Error', 'Visit ID not available.', 'error');
                this.closeQuickAction();
            }
        }, 200);
    }

    async performPunchOut() {
    try {
        const position = await this.getGeolocation();

        const result = await checkoutVisit({
            visitId: this.recordId,
            latitude: position.coords.latitude,
            longitude: position.coords.longitude
        });

        this.showToast('Success', '✅ Successfully punched out for this visit.', 'success');
        this.closeQuickAction();

        setTimeout(() => {
            window.location.reload();
        }, 1200);

    } catch (error) {
        const errorMsg = error?.body?.message || error.message || 'An error occurred.';

        if (errorMsg.includes('Already punched out')) {
            this.showToast('Already Done', '✅ You have already punched out for this visit.', 'info');
        } else {
            this.showToast('Error', errorMsg, 'error');
        }

        this.closeQuickAction();
        this.closeModal();
    } finally {
        this.isLoading = false;
    }
}


    getGeolocation() {
        return new Promise((resolve, reject) => {
            if (navigator.geolocation) {
                navigator.geolocation.getCurrentPosition(
                    position => resolve(position),
                    error => {
                        let errorMsg = '';
                        switch (error.code) {
                            case error.PERMISSION_DENIED:
                                errorMsg = 'User denied the request for geolocation.';
                                break;
                            case error.POSITION_UNAVAILABLE:
                                errorMsg = 'Location information is unavailable.';
                                break;
                            case error.TIMEOUT:
                                errorMsg = 'The request to get user location timed out.';
                                break;
                            default:
                                errorMsg = 'Unknown geolocation error.';
                        }
                        reject(new Error(errorMsg));
                    },
                    { timeout: 10000, enableHighAccuracy: true }
                );
            } else {
                reject(new Error('Geolocation is not supported by this browser.'));
            }
        });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title,
            message,
            variant,
            mode: 'dismissible'
        }));
    }

    closeQuickAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    closeModal() {
        const closeEvent = new CustomEvent('cancel');
        this.dispatchEvent(closeEvent);
    }
}