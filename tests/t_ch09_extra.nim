# Extra tests for bugs found after implementing the book chapters.
# These tests are not part of the test suite of "The Ray Tracer Challenge";
# they cover behaviour that the book tests do not exercise.
# Each test name starts with [bug] and the comment states what was wrong.

import unittest
import math

import beam/api


suite "Chapter 9 extra tests (bugs found later)":
    test "[bug] color_at() must use the same hit rule as hit()":
        var w = world()
        w.entities.add([sphere().Entity])
        w.lights.add([point_light(point(2, 3, 5), color(1, 1, 1))])

        # The ray starts exactly on the surface and goes outwards. The
        # intersections are t = 0 (the surface itself) and t = -2 (behind the
        # ray). hit() requires a positive t, so there is no hit.
        # bug: color_at() accepted t >= 0 and shaded the surface the ray started
        # on, which gave the ambient term (0.1, 0.1, 0.1) instead of black.
        let r = ray(point(0, 0, 1), vector(0, 0, 1))
        check: w.color_at(r) ~= Color.BLACK

    test "[bug] color_at() returns black when there is no hit":
        var w = world()
        w.entities.add([sphere().Entity])
        w.lights.add([point_light(point(0, 0, -10), color(1, 1, 1))])

        let r = ray(point(0, 5, 0), vector(1, 0, 0))
        check: w.color_at(r) == Color.BLACK
