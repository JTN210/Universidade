package Topologia;
import java.util.ArrayList;
import java.util.List;

public class Router {
    private int id;
    private String name;
    private List<Links> connection;

    public Router(int id, String name,List<Links> connection)
    {
        this.id = id;
        this.name = name;
        this.connection =  connection != null ? new ArrayList<>(connection) : new ArrayList<>();
    }

    public int get_id(){return this.id;}
    public String get_name(){return this.name;}
    public List<Links> get_Connection(){return this.connection;} 

    public Router clone()
    {
        List<Links> clonedConnections = new ArrayList<>();
        if (this.connection != null) {
            for (Links link : this.connection) {
                clonedConnections.add(link.clone());
            }
        }
        return new Router(this.id,this.name,clonedConnections);
    }
}
