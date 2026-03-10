trigger newaccounttrigger on Account (before insert) {
system.debug('the new account record is inserted');
}