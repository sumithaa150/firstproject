trigger PreventAccountInsertWithoutRating on Account (before insert) {
    for (Account acc : Trigger.new) {
        if (String.isBlank(acc.Rating)) {
            acc.addError('Account rating must be filled before saving the records.');
        }
    }
}