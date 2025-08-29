import { LightningElement, wire, track } from 'lwc';
import checkExistingVisit from '@salesforce/apex/CheckInController.hasExistingVisitToday';
import createDayVisit from '@salesforce/apex/CheckInController.createDayVisit';
import checkInIllustration from '@salesforce/resourceUrl/checkInImage';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';

export default class CheckInDayVisitPlan extends LightningElement {
    @track isButtonDisabled = false;
    @track showCheckInButton = true;
    @track existingCheckInTime = '';
    checkInImage = checkInIllustration;
    wiredVisitPlanResult;

    // Wire method to check for existing visit plan
    @wire(checkExistingVisit)
    wiredVisitPlan(result) {
        debugger; // Debugger point 1 - check what's coming from server
        this.wiredVisitPlanResult = result;
        if (result.data) {
            console.log('Data from server:', JSON.stringify(result.data)); // Log the data
            this.showCheckInButton = !result.data.hasExistingVisit;
            this.existingCheckInTime = result.data.checkInTime || '';
            
            // Additional debug logs
            console.log('showCheckInButton set to:', this.showCheckInButton);
            console.log('hasExistingVisit:', result.data.hasExistingVisit);
            console.log('checkInTime:', result.data.checkInTime);
        } else if (result.error) {
            console.error('Error checking existing visits:', JSON.stringify(result.error));
            this.showToast('Error', result.error.body?.message || 'Error checking existing visits', 'error');
            this.showCheckInButton = true; // Default to showing button if error occurs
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
        debugger; // Debugger point 2 - check when button is clicked
        this.isButtonDisabled = true;
        try {
            const position = await this.getGeolocation();
            const result = await createDayVisit({ 
                latitude: position.coords.latitude, 
                longitude: position.coords.longitude 
            });

            console.log('Check-in result:', JSON.stringify(result)); // Log the result

            // ✅ Disable the button and update local UI state immediately
            this.showCheckInButton = false;
            this.existingCheckInTime = result.Check_In_Date_Time__c;

            this.showToast('Success', 'Check-in recorded successfully!', 'success');
            this.dispatchEvent(new CustomEvent('checkinsuccess'));

            // ✅ Refresh Apex result for safety if needed in other components
            await refreshApex(this.wiredVisitPlanResult);
            
        } catch (error) {
            console.error('Check-in error:', JSON.stringify(error));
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
        switch(error.code) {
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