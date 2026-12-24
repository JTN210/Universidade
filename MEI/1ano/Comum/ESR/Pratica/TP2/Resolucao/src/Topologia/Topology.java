package Topologia;

import java.io.File;
import java.io.IOException;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;

import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.parsers.ParserConfigurationException;

import org.w3c.dom.Document;
import org.w3c.dom.Element;
import org.w3c.dom.NodeList;
import org.xml.sax.SAXException;

public class Topology {
    private Map<String, PC> pc;
    private Map<String, Router> router;

    private Map<Integer, String> nodeNamesById;

    private final Map<String, Set<String>> adj = new HashMap<>();

    public Topology(Map<String, PC> pc, Map<String, Router> router) {
        this.pc = pc != null ? new HashMap<>(pc) : new HashMap<>();
        this.router = router != null ? new HashMap<>(router) : new HashMap<>();
        this.nodeNamesById = new HashMap<>();
    }

    public Topology(String xmlPath) throws ParserConfigurationException, SAXException, IOException {
        this.pc = new HashMap<>();
        this.router = new HashMap<>();
        this.nodeNamesById = new HashMap<>();
        loadFromXml(xmlPath);
    }

    public Map<String, PC> getPc() {
        return this.pc;
    }

    public Map<String, Router> getRouter() {
        return this.router;
    }

    public Map<String, Set<String>> getAdj() {
        return Collections.unmodifiableMap(this.adj);
    }

    private void loadFromXml(String xmlPath) throws ParserConfigurationException, SAXException, IOException {
        DocumentBuilderFactory factory = DocumentBuilderFactory.newInstance();
        factory.setFeature("http://apache.org/xml/features/disallow-doctype-decl", true);
        Document doc = factory.newDocumentBuilder().parse(new File(xmlPath));

        readDevices(doc);
        readNetworks(doc);
        readLinks(doc);
    }

    private void readDevices(Document doc) {
        NodeList devices = doc.getElementsByTagName("device");

        for (int i = 0; i < devices.getLength(); i++) {
            Element device = (Element) devices.item(i);

            int id = Integer.parseInt(device.getAttribute("id"));
            String name = device.getAttribute("name");
            String type = device.getAttribute("type");

            this.nodeNamesById.put(id, name);

            if (type.equalsIgnoreCase("router")) {
                this.router.put(name, new Router(id, name, null));
            } else if (type.equalsIgnoreCase("PC") || type.equalsIgnoreCase("host")) {
                boolean isHost = type.equalsIgnoreCase("host")
                        || device.getAttribute("icon").toLowerCase().contains("host")
                        || name.toLowerCase().startsWith("host");
                this.pc.put(name, new PC(id, name, isHost, null));
            }
        }
    }

    private void readNetworks(Document doc) {
        NodeList networks = doc.getElementsByTagName("network");

        for (int i = 0; i < networks.getLength(); i++) {
            Element network = (Element) networks.item(i);
            int id = Integer.parseInt(network.getAttribute("id"));
            this.nodeNamesById.put(id, network.getAttribute("name"));
        }
    }

    private void readLinks(Document doc) {
        NodeList links = doc.getElementsByTagName("link");

        for (int i = 0; i < links.getLength(); i++) {
            Element link = (Element) links.item(i);
            addInterface(link, "node1", "iface1");
            addInterface(link, "node2", "iface2");
            addAdjacency(link);
        }
    }

    private void addInterface(Element link, String nodeAttr, String ifaceTag) {
        NodeList ifaces = link.getElementsByTagName(ifaceTag);
        if (ifaces.getLength() == 0)
            return;

        Element iface = (Element) ifaces.item(0);
        int nodeId = Integer.parseInt(link.getAttribute(nodeAttr));

        String nodeName = this.nodeNamesById.get(nodeId);
        if (nodeName == null)
            return;

        String ip4 = iface.getAttribute("ip4");
        Links l = new Links(
                Integer.parseInt(iface.getAttribute("id")),
                iface.getAttribute("name"),
                ip4.isEmpty() ? null : ip4);

        PC p = this.pc.get(nodeName);
        if (p != null) {
            p.get_Connection().add(l);
            return;
        }

        Router r = this.router.get(nodeName);
        if (r != null) {
            r.get_Connection().add(l);
        }
    }

    private void addAdjacency(Element link) {
        String a = this.nodeNamesById.get(Integer.parseInt(link.getAttribute("node1")));
        String b = this.nodeNamesById.get(Integer.parseInt(link.getAttribute("node2")));
        if (a == null || b == null)
            return;

        this.adj.computeIfAbsent(a, k -> new HashSet<>()).add(b);
        this.adj.computeIfAbsent(b, k -> new HashSet<>()).add(a);
    }

    public void print() {
        System.out.println("=== PCs (" + this.pc.size() + ") ===");
        for (PC p : new TreeMap<>(this.pc).values()) {
            System.out.println(p.get_name() + " (id=" + p.get_id() + ")" + (p.get_isHost() ? " [Host]" : ""));
            printLinks(p.get_Connection());
        }

        System.out.println("=== Routers (" + this.router.size() + ") ===");
        for (Router r : new TreeMap<>(this.router).values()) {
            System.out.println(r.get_name() + " (id=" + r.get_id() + ")");
            printLinks(r.get_Connection());
        }
    }

    private void printLinks(List<Links> connections) {
        for (Links l : connections) {
            System.out.println("    " + l.get_name() + " (id=" + l.get_id() + ") -> " + l.get_ipv4());
        }
    }

    public Topology clone() {
        Map<String, PC> clonedPc = new HashMap<>();
        for (Map.Entry<String, PC> entry : this.pc.entrySet()) {
            clonedPc.put(entry.getKey(), entry.getValue().clone());
        }

        Map<String, Router> clonedRouter = new HashMap<>();
        for (Map.Entry<String, Router> entry : this.router.entrySet()) {
            clonedRouter.put(entry.getKey(), entry.getValue().clone());
        }

        Topology t = new Topology(clonedPc, clonedRouter);
        t.nodeNamesById.putAll(this.nodeNamesById);
        this.adj.forEach((k, v) -> t.adj.put(k, new HashSet<>(v)));
        return t;
    }
}