def trace_reachable_graph(nodes: list, output_id: str) -> tuple:
    """
    Returns a tuple of reachable ID and parent-to-child edge lists.
    """
    d = dict()
    for node in nodes:
        d[node["id"]] = node
    reachable = set()
    stack = [output_id]
    while stack:
        cur_node_id = stack.pop()
        if cur_node_id in reachable:
            continue 
        reachable.add(cur_node_id)
        for node_id in d[cur_node_id]["parents"]:
            stack.append(node_id)
    ans = []
    edges = []
    for node in nodes:
        if node["id"] in reachable:
            ans.append(node["id"])
            for parent_id in node["parents"]:
                edges.append([parent_id, node["id"]])

    return (ans, edges)
        
        
            