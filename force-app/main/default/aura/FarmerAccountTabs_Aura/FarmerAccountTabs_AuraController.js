({
    doInit : function(component, event, helper) {
        
        if (!component.get("v.recordId")) {
            var pageRef = component.get("v.pageReference");
            if (pageRef && pageRef.state && pageRef.state.recordId) {
                component.set("v.recordId", pageRef.state.recordId);
            }
        }
    },
    handleCloseModal : function(component, event, helper) {
        $A.get("e.force:closeQuickAction").fire();
        $A.get("e.force:refreshView").fire(); 
    }
})