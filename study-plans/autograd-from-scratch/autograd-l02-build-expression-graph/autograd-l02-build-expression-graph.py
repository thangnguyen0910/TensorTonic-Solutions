def build_expression_graph(leaves: list, operations: list) -> tuple:
    """
    Returns a tuple of the node list and final node ID.
    """
    ans = []
    d = dict()
    for leave in leaves:
        new_node = {
            "id": leave["id"],
            "data": leave["data"],
            "grad": 0,
            "op": "",
            "parents": [],
        }
        d[leave["id"]] = new_node 
        ans.append(new_node)

    for operation in operations:
        new_data = 0 
        left_val = d[operation["left"]]["data"]
        right_val = d[operation["right"]]["data"]
        if operation["op"] == "+":
            new_data = left_val + right_val 
        elif operation["op"] == "*":
            new_data = left_val * right_val 
        new_node = {
            "id": operation["id"],
            "data": new_data,
            "grad": 0,
            "op": operation["op"],
            "parents": [operation["left"], operation["right"]]
        }
        ans.append(new_node)
        d[operation["id"]] = new_node

    return (ans, ans[-1]["id"])
