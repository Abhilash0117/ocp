import { LightningElement, api, track } from 'lwc';
import createVisitForToday from '@salesforce/apex/VisitController.createVisitForToday';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class CreateVisitonEvent extends LightningElement {
    @api recordId;
    @track isLoading = false;
    @track showCheckInComponent = false;

    connectedCallback() {
        this.createVisit();
    }

    async createVisit() {
        this.isLoading = true;

        try {
            const position = await this.getGeolocation();

            const result = await createVisitForToday({
                eventId: this.recordId,
                latitude: position.coords.latitude,
                longitude: position.coords.longitude
            });

            this.showToast('Success', 'Visit created successfully', 'success');

            this.passedvaluetoparetn(true);

        } catch (error) {
            this.isLoading = false;

            const errorMsg = error?.body?.message || error.message || 'Unknown error';
            console.error('Error creating visit:', errorMsg);

            // ✅ Updated logic here
            if (errorMsg.includes('Please check in first')) {
                this.showToast('Check-In Required', errorMsg, 'warning');
                this.showCheckInComponent = true;

            } else if (errorMsg.includes('already linked')) {
                this.showToast('Warning', errorMsg, 'warning');

                // Don't retry, don't close — user is informed
                // Optional: you can still call this.passedvaluetoparetn(true); if desired

            } else {
                this.showToast('Error', errorMsg, 'error');
                this.passedvaluetoparetn(false);
            }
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

    passedvaluetoparetn(closed) {
        this.dispatchEvent(new CloseActionScreenEvent());

        const event = new CustomEvent('closequickaction', {
            detail: { isclosed: closed },
            bubbles: true,
            composed: true
        });

        this.dispatchEvent(event);
    }

    handleCheckInSuccess() {
        console.log('Check-in success event received.');

        this.showCheckInComponent = false;

        setTimeout(() => {
            this.createVisit();
        }, 300);
    }
}


/*import { LightningElement, api, track } from 'lwc';
import createVisitForToday from '@salesforce/apex/VisitController.createVisitForToday';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class CreateVisitonEvent extends LightningElement {
    @api recordId;
    @track isLoading = false;
    @track showCheckInComponent = false;

    connectedCallback() {
        this.createVisit();
    }

    async createVisit() {
        this.isLoading = true;

        try {
            const position = await this.getGeolocation();

            const result = await createVisitForToday({
                eventId: this.recordId,
                latitude: position.coords.latitude,
                longitude: position.coords.longitude
            });

            this.showToast('Success', 'Visit created successfully', 'success');

            this.passedvaluetoparetn(true);

        } catch (error) {
            this.isLoading = false;

            const errorMsg = error?.body?.message || error.message || 'Unknown error';
            console.error('Error creating visit:', errorMsg);

            if (errorMsg.includes('Please check in first')) {
                this.showToast('Check-In Required', errorMsg, 'warning');

                this.showCheckInComponent = true;

            } else {
                this.showToast('Error', errorMsg, 'error');

                this.passedvaluetoparetn(false);
            }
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

    passedvaluetoparetn(closed) {
        this.dispatchEvent(new CloseActionScreenEvent());

        const event = new CustomEvent('closequickaction', {
            detail: { isclosed: closed },
            bubbles: true,
            composed: true
        });

        this.dispatchEvent(event);
    }

    handleCheckInSuccess() {
        console.log('Check-in success event received.');

        this.showCheckInComponent = false;

        setTimeout(() => {
            this.createVisit();
        }, 300);
    }
}*/