package Topologia;
import java.util.ArrayList;
import java.util.List;

public class PC {
    private int id;
    private String name;
    private boolean isHost;
    private List<Links> connection;


    public PC(int id, String name, boolean isHost,List<Links> connection)
    {
        this.id = id;
        this.name = name;
        this.isHost = isHost;
        this.connection = connection != null ? new ArrayList<>(connection) : new ArrayList<>();
    }

    public int get_id(){return this.id;}
    public String get_name(){return this.name;}
    public boolean get_isHost(){return this.isHost;}
    public List<Links> get_Connection(){return this.connection;} 

    public PC clone()
    {
        List<Links> clonedConnections = new ArrayList<>();
        if (this.connection != null) {
            for (Links link : this.connection) {
                clonedConnections.add(link.clone());
            }
        }
        return new PC(this.id,this.name,this.isHost,clonedConnections);
    }
}
