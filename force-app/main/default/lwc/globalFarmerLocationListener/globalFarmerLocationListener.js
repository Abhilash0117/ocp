import { LightningElement, api } from 'lwc';
import { subscribe, unsubscribe, onError } from 'lightning/empApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import userId from '@salesforce/user/Id';
import { getRecordNotifyChange } from 'lightning/uiRecordApi';


import getPendingFarmers from '@salesforce/apex/FarmerLocationService.getPendingFarmersForCurrentUser';
import updateFarmerLocation from '@salesforce/apex/FarmerLocationService.updateFarmerLocation';
import handleLocationCaptureFailure from '@salesforce/apex/FarmerLocationService.handleLocationCaptureFailure';


import getPendingRetailers from '@salesforce/apex/RetailerLocationService.getPendingRetailersForCurrentUser';
import updateRetailerLocation from '@salesforce/apex/RetailerLocationService.updateRetailerLocation';
import handleRetailerLocationCaptureFailure from '@salesforce/apex/RetailerLocationService.handleLocationCaptureFailure';

export default class GlobalFarmerLocationListener extends LightningElement {
    subscription = {};
    channelName = '/event/Farmer_Location_Capture_Event__e';
    currentUserId = userId;
    pendingFarmers = [];
    pendingRetailers = [];
    checkInterval;
    isProcessing = false;

    connectedCallback() {
        console.log('Global Farmer Location Listener Started!');
        console.log('Current User ID:', this.currentUserId);

        this.subscribeToLocationEvent();
        this.checkPendingFarmers();
        this.checkPendingRetailers();

        this.checkInterval = setInterval(() => {
            this.checkPendingFarmers();
            this.checkPendingRetailers();
        }, 3000);
    }

    disconnectedCallback() {
        this.unsubscribeFromLocationEvent();
        if (this.checkInterval) {
            clearInterval(this.checkInterval);
        }
    }

    async checkPendingFarmers() {
        try {
            const farmers = await getPendingFarmers();
            if (farmers && farmers.length > 0) {
                console.log(`Found ${farmers.length} pending farmers`);
                for (const farmer of farmers) {
                    await this.captureAndUpdateLocation(farmer.Id);
                }
            }
        } catch (error) {
            console.error('Error checking pending farmers:', error);
        }
    }

    async checkPendingRetailers() {
        try {
            const retailers = await getPendingRetailers();
            if (retailers && retailers.length > 0) {
                console.log(`Found ${retailers.length} pending retailers`);
                for (const retailer of retailers) {
                    await this.captureAndUpdateRetailerLocation(retailer.Id);
                }
            }
        } catch (error) {
            console.error('Error checking pending retailers:', error);
        }
    }

    subscribeToLocationEvent() {
        const messageCallback = (response) => {
            console.log('Platform event received:', response);

            const eventUserId = response.data?.payload?.User_Id__c;
            const farmerId = response.data?.payload?.Farmer_Id__c;
            const visitId = response.data?.payload?.Visit_Id__c;
            const retailerId = response.data?.payload?.Retailer_Id__c;


            if ((farmerId && eventUserId === this.currentUserId) ||
                (retailerId && eventUserId === this.currentUserId)) {
                this.captureLocationAndUpdateRecords(farmerId, retailerId, eventUserId);
            }
        };

        subscribe(this.channelName, -1, messageCallback).then(response => {
            console.log('Subscribed to location events');
            this.subscription = response;
        }).catch(error => {
            console.error('Error subscribing:', error);
        });
    }

    async captureAndUpdateLocation(farmerId) {
        console.log('Capturing location for farmer:', farmerId);

        try {
            const location = await this.getCurrentLocation();

            await updateFarmerLocation({
                farmerId: farmerId,
                latitude: location.latitude,
                longitude: location.longitude
            });

            getRecordNotifyChange([{ recordId: farmerId }]);

            console.log('Farmer location updated successfully');

        } catch (error) {
            console.error('Error capturing farmer location:', error);

            await handleLocationCaptureFailure({
                farmerId: farmerId,
                errorMessage: error.message || 'Unknown error'
            });

            // this.showToast('Error', 'Failed to capture farmer location', 'error');
        }
    }

    async captureAndUpdateRetailerLocation(retailerId) {
        console.log('Capturing location for retailer:', retailerId);

        try {
            const location = await this.getCurrentLocation();

            await updateRetailerLocation({
                retailerId: retailerId,
                latitude: location.latitude,
                longitude: location.longitude
            });

            getRecordNotifyChange([{ recordId: retailerId }]);


            console.log('Retailer location updated successfully');

        } catch (error) {
            console.error('Error capturing retailer location:', error);

            await handleRetailerLocationCaptureFailure({
                retailerId: retailerId,
                errorMessage: error.message || 'Unknown error'
            });

            // this.showToast('Error', 'Failed to capture retailer location', 'error');
        }
    }

    // async captureAndUpdateVisitLocation(visitId) {
    //     console.log('Capturing location for visit:', visitId);

    //     try {
    //         const location = await this.getCurrentLocation();

    //         await updateVisitLocation({
    //             visitId: visitId,
    //             latitude: location.latitude,
    //             longitude: location.longitude
    //         });

    //         console.log('Visit location updated successfully');

    //     } catch (error) {
    //         console.error('Error capturing visit location:', error);
    //         // this.showToast('Error', 'Failed to capture visit location', 'error');
    //     }
    // }

    async captureLocationAndUpdateRecords(farmerId, retailerId, eventUserId) {
        console.log('Capturing location for records:', { farmerId, retailerId, visitId });

        let location;
        let anyUpdateSucceeded = false;

        try {

            location = await this.getCurrentLocation();
            console.log('Location captured:', location);
        } catch (error) {
            console.error('Failed to capture GPS location:', error);
            //this.showToast('Error', `GPS Error: ${error.message}`, 'error');


            if (farmerId && eventUserId === this.currentUserId) {
                await handleLocationCaptureFailure({ farmerId, errorMessage: error.message });
            }
            if (retailerId && eventUserId === this.currentUserId) {
                await handleRetailerLocationCaptureFailure({ retailerId, errorMessage: error.message });
            }
            return;
        }

        if (farmerId && eventUserId === this.currentUserId) {
            try {
                await updateFarmerLocation({
                    farmerId: farmerId,
                    latitude: location.latitude,
                    longitude: location.longitude
                });
                anyUpdateSucceeded = true;
                console.log('Farmer location updated successfully');
            } catch (error) {
                console.error('Farmer update error:', error);
                await handleLocationCaptureFailure({
                    farmerId: farmerId,
                    errorMessage: error.message
                });
            }
        }


        if (retailerId && eventUserId === this.currentUserId) {
            try {
                await updateRetailerLocation({
                    retailerId: retailerId,
                    latitude: location.latitude,
                    longitude: location.longitude
                });
                anyUpdateSucceeded = true;
                console.log('Retailer location updated successfully');
            } catch (error) {
                console.error('Retailer update error:', error);
                await handleRetailerLocationCaptureFailure({
                    retailerId: retailerId,
                    errorMessage: error.message
                });
            }
        }


        if (anyUpdateSucceeded) {

            //this.showToast('Success', 'Location captured successfully', 'success');
        } else {

            //this.showToast('Error', 'Failed to update location', 'error');
        }
    }
    // In your custom LWC
    async createFarmerWithLocation() {
        try {
            // Capture location first
            const location = await this.getCurrentLocation();

            // Add location to farmer data
            this.farmerData.Geo_Location__Latitude__s = location.latitude;
            this.farmerData.Geo_Location__Longitude__s = location.longitude;
            this.farmerData.Location_Status__c = 'Updated';

            // Create farmer with location
            const farmerId = await createFarmerFromLWC({
                farmer: this.farmerData,
                captureVisitLocation: true,
                visitLatitude: location.latitude,
                visitLongitude: location.longitude
            });

        } catch (error) {
            console.error('Error:', error);
        }
    }

    @api
    async captureLocationImmediately(recordId, sObjectType) {
        if (this.isProcessing) return;

        this.isProcessing = true;
        try {
            if (sObjectType === 'Farmer__c') {
                await this.captureAndUpdateLocation(recordId);
            } else if (sObjectType === 'Account') {
                await this.captureAndUpdateRetailerLocation(recordId);
            }
        } finally {
            this.isProcessing = false;
        }
    }

    // getCurrentLocation() {
    //     return new Promise((resolve, reject) => {
    //         navigator.geolocation.getCurrentPosition(
    //             (position) => {
    //                 resolve({
    //                     latitude: position.coords.latitude,
    //                     longitude: position.coords.longitude
    //                 });
    //             },
    //             (error) => reject(error),
    //             {
    //                 enableHighAccuracy: true,
    //                 timeout: 10000,
    //                 maximumAge: 0
    //             }
    //         );
    //     });
    // }

    getCurrentLocation() {
        return new Promise((resolve, reject) => {
            if (!navigator.geolocation) {
                reject(new Error('Geolocation not supported'));
                return;
            }

            navigator.geolocation.getCurrentPosition(
                (position) => {
                    resolve({
                        latitude: position.coords.latitude,
                        longitude: position.coords.longitude
                    });
                },
                (error) => {
                    let errorMsg = 'Unknown error';
                    switch (error.code) {
                        case 1:
                            errorMsg = 'Location permission denied';
                            break;
                        case 2:
                            errorMsg = 'Location unavailable';
                            break;
                        case 3:
                            errorMsg = 'Location request timeout';
                            break;
                    }
                    reject(new Error(errorMsg));
                },
                {
                    enableHighAccuracy: true,
                    timeout: 10000,
                    maximumAge: 0
                }
            );
        });
    }

    unsubscribeFromLocationEvent() {
        if (this.subscription) {
            unsubscribe(this.subscription, response => {
                console.log('Unsubscribed from channel');
            });
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
            mode: 'dismissable'
        }));
    }
}