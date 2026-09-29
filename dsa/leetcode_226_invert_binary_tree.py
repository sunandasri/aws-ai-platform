"""LeetCode 226: Invert Binary Tree.

Difficulty: Easy
Core Concept: Swapping left and right child pointers at each node recursively.
Time Complexity: O(N) where N is the number of nodes in the binary tree.
Space Complexity: O(H) where H is the height of the tree (recursion call stack).
"""

from __future__ import annotations


class TreeNode:
    """Definition for a binary tree node."""

    def __init__(
        self,
        val: int = 0,
        left: TreeNode | None = None,
        right: TreeNode | None = None,
    ) -> None:
        self.val = val
        self.left = left
        self.right = right


class Solution:
    """Solution for LeetCode 226."""

    def invertTree(self, root: TreeNode | None) -> TreeNode | None:
        """Inverts a binary tree by recursively swapping left and right subtrees.

        Args:
            root: Root node of the binary tree.

        Returns:
            Root of the inverted binary tree.
        """
        if not root:
            return None

        # Recursively invert subtrees and swap
        root.left, root.right = self.invertTree(root.right), self.invertTree(root.left)
        return root


def tree_to_list(root: TreeNode | None) -> list[int | None]:
    """Helper to serialize a binary tree level-by-level into a list for assertions."""
    if not root:
        return []
    result: list[int | None] = []
    queue: list[TreeNode | None] = [root]
    while queue:
        node = queue.pop(0)
        if node:
            result.append(node.val)
            queue.append(node.left)
            queue.append(node.right)
        else:
            result.append(None)
    # Trim trailing Nones
    while result and result[-1] is None:
        result.pop()
    return result


def test_invert_empty_tree():
    """Inverting an empty tree returns None."""
    solution = Solution()
    assert solution.invertTree(None) is None


def test_invert_single_node():
    """Inverting a single node returns the same node."""
    solution = Solution()
    root = TreeNode(1)
    inverted = solution.invertTree(root)
    assert inverted is not None
    assert inverted.val == 1
    assert inverted.left is None
    assert inverted.right is None


def test_invert_balanced_tree():
    """Inverting [4, 2, 7, 1, 3, 6, 9] produces [4, 7, 2, 9, 6, 3, 1]."""
    #        4
    #      /   \
    #     2     7
    #    / \   / \
    #   1   3 6   9
    root = TreeNode(4)
    root.left = TreeNode(2, TreeNode(1), TreeNode(3))
    root.right = TreeNode(7, TreeNode(6), TreeNode(9))

    solution = Solution()
    inverted = solution.invertTree(root)

    assert tree_to_list(inverted) == [4, 7, 2, 9, 6, 3, 1]


def test_invert_asymmetric_tree():
    """Inverting [2, 1, 3] produces [2, 3, 1]."""
    root = TreeNode(2, TreeNode(1), TreeNode(3))
    solution = Solution()
    inverted = solution.invertTree(root)
    assert tree_to_list(inverted) == [2, 3, 1]
