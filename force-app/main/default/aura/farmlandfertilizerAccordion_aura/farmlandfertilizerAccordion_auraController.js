({
    doInit: function(component, event, helper) {
        debugger;
        const recordId = component.get("v.recordId");
        console.log('RecordId in Aura component:', recordId); // <-- Print recordId
        const isMobile = $A.get("$Browser.formFactor") === "PHONE";
        component.set("v.isMobile", isMobile);
 
        if (recordId && recordId.startsWith('001')) {
            component.set("v.objectApiName", "Account");
        } else if (recordId && recordId.startsWith('a01')) {
            component.set("v.objectApiName", "Farmlands__c");
        } else if (recordId && recordId.startsWith('a03')) {
            component.set("v.objectApiName", "Farmer__c");
        }
 
        if (!isMobile) {
            const workspaceAPI = component.find("workspace");
            workspaceAPI.getFocusedTabInfo()
                .then(response => {
                    component.set('v.newTabId', response.tabId);
                    console.log('Focused Tab ID:', response.tabId); // <-- Print tab ID
                })
                .catch(error => {
                    console.error('Error fetching focused tab info:', error);
                });
        }
    },
    handleCloseModal : function(component, event, helper) {
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();    
    },
    handleTrialCreated: function(component, event, helper) {
        const trialId = event.getParam('trialId');
        console.log('Trial Created Id:', trialId);
        const isMobile = component.get("v.isMobile");
        if (isMobile) {
            const navEvt = $A.get("e.force:navigateToSObject");
            navEvt.setParams({
                "recordId": trialId,
                "slideDevName": "related"
            });
            navEvt.fire();
        } else {
            const workspaceAPI = component.find("workspace");
            workspaceAPI.openTab({
                pageReference: {
                    type: "standard__recordPage",
                    attributes: {
                        recordId: trialId,
                        actionName: "view"
                    }
                },
                focus: true
            }).then(() => {
                workspaceAPI.closeTab({ tabId: component.get('v.newTabId') });
            }).catch(error => {
                console.error('Error opening or closing workspace tabs:', error);
            });
        }
    }
})