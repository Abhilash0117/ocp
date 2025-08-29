({
    handleCloseModal: function(component, event, helper) {
        console.log("Closing the popup");
        // Ensure we close the action panel
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
        
        // Refresh the view after a short delay
        setTimeout(function() {
            $A.get('e.force:refreshView').fire();
        }, 1000);
    },
    
    doInit: function(component, event, helper) {
        // Optional initialization logic if needed
    }
})