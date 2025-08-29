({
    doInit: function(component, event, helper) {
        debugger;
        const recordId = component.get("v.recordId");
        const isMobile = $A.get("$Browser.formFactor") === "PHONE";
        component.set("v.isMobile", isMobile);

        if (recordId && recordId.startsWith('001')) {
            component.set("v.objectApiName", "Account");
        } else if (recordId && recordId.startsWith('a01')) {
            component.set("v.objectApiName", "Farmlands__c");
        }else if (recordId && recordId.startsWith('a03')) {
            component.set("v.objectApiName", "Farmer__c");
        }

        if (!isMobile) {
            const workspaceAPI = component.find("workspace");
            workspaceAPI.getFocusedTabInfo()
                .then(response => {
                    component.set('v.newTabId', response.tabId);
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

   /* handleCloseAction: function(component, event, helper) {
        const isMobile = component.get("v.isMobile");
        
        if (isMobile) {
            // Close the quick action on mobile
            $A.get("e.force:closeQuickAction").fire();
        } else {
            // On desktop, close the tab if it exists
            const newTabId = component.get("v.newTabId");
            if (newTabId) {
                const workspaceAPI = component.find("workspace");
                workspaceAPI.closeTab({ tabId: newTabId })
                    .catch(error => {
                        console.error('Error closing tab:', error);
                        // Fallback to closing the action if tab closing fails
                        $A.get("e.force:closeQuickAction").fire();
                    });
            } else {
                // Fallback if no tab ID is available
                $A.get("e.force:closeQuickAction").fire();
            }
        }
    },*/

    handleTrialCreated: function(component, event, helper) {
        const trialId = event.getParam('trialId');
        const isMobile = component.get("v.isMobile");
 
        if (isMobile) {
            // On mobile, navigate to the record page directly
            const navEvt = $A.get("e.force:navigateToSObject");
            navEvt.setParams({
                "recordId": trialId,
                "slideDevName": "related"
            });
            navEvt.fire();
        } else {
            // On desktop, open the record in a new tab and close the old tab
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
                // Close the previously focused tab
                workspaceAPI.closeTab({ tabId: component.get('v.newTabId') });
            }).catch(error => {
                console.error('Error opening or closing workspace tabs:', error);
            });
        }
    }
})