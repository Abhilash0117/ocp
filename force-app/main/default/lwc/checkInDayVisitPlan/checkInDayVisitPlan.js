import { LightningElement, wire, track } from 'lwc';
import checkExistingVisit from '@salesforce/apex/CheckInController.hasExistingVisitToday';
import createDayVisit from '@salesforce/apex/CheckInController.createDayVisit';
import checkOutDayVisit from '@salesforce/apex/CheckInController.checkOutDayVisit';
import checkInIllustration from '@salesforce/resourceUrl/checkInImage';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';

export default class CheckInDayVisitPlan extends LightningElement {
    @track isButtonDisabled = false;
    @track showCheckInButton = true;
    @track existingCheckInTime = '';
    @track existingCheckOutTime = '';
    @track hasCheckedOut = false;
    @track totalDistanceCovered;
    checkInImage = checkInIllustration;
    wiredVisitPlanResult;

    @wire(checkExistingVisit)
    wiredVisitPlan(result) {
        this.wiredVisitPlanResult = result;
        if (result.data) {
            this.existingCheckInTime = result.data.checkInTime || '';
            this.existingCheckOutTime = result.data.checkOutTime || '';
            this.hasCheckedOut = !!result.data.checkOutTime;
            this.totalDistanceCovered = result.data.totalDistanceCovered || '0 ';

            // show check-in button only if no check-in yet
            this.showCheckInButton = !this.existingCheckInTime;
        } else if (result.error) {
            this.showToast('Error', result.error.body?.message || 'Error checking existing visits', 'error');
            this.showCheckInButton = true;
        }
    }

    get todayDate() {
        const today = new Date();
        return today.toLocaleDateString('en-US', {
            weekday: 'long',
            year: 'numeric',
            month: 'long',
            day: 'numeric'
        });
    }

    async handleCheckIn() {
        this.isButtonDisabled = true;
        try {
            const position = await this.getGeolocation();
            const result = await createDayVisit({
                latitude: position.coords.latitude,
                longitude: position.coords.longitude
            });

            this.showCheckInButton = false;
            this.existingCheckInTime = result.Check_In_Date_Time__c;

            this.showToast('Success', 'Check-in recorded successfully!', 'success');
            this.dispatchEvent(new CustomEvent('checkinsuccess'));

            await refreshApex(this.wiredVisitPlanResult);
        } catch (error) {
            this.showToast('Error', error.body?.message || error.message, 'error');
        } finally {
            this.isButtonDisabled = false;
        }
    }

    async handleCheckOut() {
        this.isButtonDisabled = true;
        try {
            const position = await this.getGeolocation();
            const result = await checkOutDayVisit({
                latitude: position.coords.latitude,
                longitude: position.coords.longitude
            });

            this.existingCheckOutTime = result.Check_Out_Date_Time__c;
            this.hasCheckedOut = true;

            this.showToast('Success', 'Checked out successfully!', 'success');
            this.dispatchEvent(new CustomEvent('checkoutsuccess'));

            await refreshApex(this.wiredVisitPlanResult);
        } catch (error) {
            this.showToast('Error', error.body?.message || error.message, 'error');
        } finally {
            this.isButtonDisabled = false;
        }
    }

    getGeolocation() {
        return new Promise((resolve, reject) => {
            if (navigator.geolocation) {
                navigator.geolocation.getCurrentPosition(
                    position => resolve(position),
                    error => reject(new Error(this.getGeoLocationError(error))),
                    { timeout: 10000, enableHighAccuracy: true }
                );
            } else {
                reject(new Error('Geolocation is not supported by your browser'));
            }
        });
    }

    getGeoLocationError(error) {
        switch (error.code) {
            case error.PERMISSION_DENIED:
                return 'Location access was denied. Please enable location services.';
            case error.POSITION_UNAVAILABLE:
                return 'Location information is unavailable.';
            case error.TIMEOUT:
                return 'The request to get location timed out.';
            default:
                return 'An unknown error occurred while getting location.';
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
}