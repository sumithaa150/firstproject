trigger SetAccountRating on Account (before insert, before update) {
    for (Account acc : Trigger.new) {
        if (acc.Industry == 'Media') {
            acc.Rating = 'Hot';
        }
    }
}