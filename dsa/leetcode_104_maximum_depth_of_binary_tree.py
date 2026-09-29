"""LeetCode 104: Maximum Depth of Binary Tree.

Difficulty: Easy
Core Concept: Recursive DFS traversing left and right subtrees: 1 + max(depth(left), depth(right)).
Time Complexity: O(N) where N is the number of nodes in the binary tree.
Space Complexity: O(H) where H is the height of the tree (call stack depth).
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
    """Solution for LeetCode 104."""

    def maxDepth(self, root: TreeNode | None) -> int:
        """Computes the maximum depth of a binary tree using recursive DFS.

        Args:
            root: Root node of the binary tree.

        Returns:
            The number of nodes along the longest path from root to farthest leaf.
        """
        if not root:
            return 0
        return 1 + max(self.maxDepth(root.left), self.maxDepth(root.right))


def test_max_depth_empty_tree():
    """Empty tree has depth 0."""
    solution = Solution()
    assert solution.maxDepth(None) == 0


def test_max_depth_single_node():
    """Single node tree has depth 1."""
    solution = Solution()
    root = TreeNode(1)
    assert solution.maxDepth(root) == 1


def test_max_depth_balanced_tree():
    """Tree [3, 9, 20, None, None, 15, 7] has depth 3."""
    #        3
    #       / \
    #      9   20
    #         /  \
    #        15   7
    root = TreeNode(3)
    root.left = TreeNode(9)
    root.right = TreeNode(20, TreeNode(15), TreeNode(7))

    solution = Solution()
    assert solution.maxDepth(root) == 3


def test_max_depth_skewed_tree():
    """Degenerate/skewed tree [1, None, 2, None, 3] has depth 3."""
    root = TreeNode(1, right=TreeNode(2, right=TreeNode(3)))
    solution = Solution()
    assert solution.maxDepth(root) == 3
