trigger ConEmaiPhoneTrigger on Contact (before insert) {
    
    List<Contact> CL= Trigger.new;
    ConEmailPhoneDef.CheckPhone(CL);
    ConEmailPhoneDef.CheckEmail(CL);
}