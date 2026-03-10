public class Mytask {
 private integer taskcompleted =0;
    private static integer totaltaskcompleted=0;
    
    public void dotask(){
        taskcompleted++;
        totaltaskcompleted++;
    }
    public integer gettaskcompleted(){
        return taskcompleted;
    }
    public static integer gettotaltaskcompleted(){
        return totaltaskcompleted;
    }
}