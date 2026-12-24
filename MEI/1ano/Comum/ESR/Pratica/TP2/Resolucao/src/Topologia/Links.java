package Topologia;
public class Links {
    private int id;
    private String name;
    private String ipv4;

    public Links(int id,String name,String ipv4)
    {
        this.id = id;
        this.name = name;
        this.ipv4 = ipv4;
    }

    public int get_id(){return this.id;}
    public String get_name(){return this.name;}
    public String get_ipv4(){return this.ipv4;}

    public Links clone()
    {
        return new Links(this.id, this.name, this.ipv4);
    }
}
