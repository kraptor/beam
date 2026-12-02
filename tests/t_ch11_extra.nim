# Extra tests for bugs found after implementing the book chapters.
# These tests are not part of the test suite of "The Ray Tracer Challenge";
# they cover behaviour that the book tests do not exercise.
# Each test name starts with [bug] and the comment states what was wrong.

import unittest
import math

import beam/api


suite "Chapter 11 extra tests (bugs found later)":
    test "[bug] shade_hit() adds reflection once, not once per light":
        var w = default_world()
        w.lights.add(point_light(point(0, 0, -10), color(1, 1, 1)))

        let shape = plane(
            material = material(reflective=0.5),
            transform = translation(0, -1, 0),
        )
        w.entities.add(shape.Entity)

        let
            r = ray(point(0, 0, -3), vector(0, -sqrt(2.0)/2, sqrt(2.0)/2))
            i = intersection(sqrt(2.0), shape)
            comps = prepare_computations(i, r)

        # bug: the reflection was added once per light.
        # expected with two lights = lighting per light + reflection once.
        # with the buggy code this gives (1.91875, 2.17392, 1.66358).
        check shade_hit(w, comps) ~= color(1.40840, 1.53599, 1.28082)

    test "[bug] color_at() runs the full declared bounce depth":
        # Two mutually reflective planes. Each hit gives the same lighting term
        # (ambient 0.1 + diffuse 0.9 + specular 0.9 = 1.9) and reflectivity is 1,
        # so the resulting color is one term per hit: the first hit plus one term
        # per bounce executed. That makes the executed depth visible.
        let
            lower = plane(
                material = material(reflective=1),
                transform = translation(0, -1, 0),
            )
            upper = plane(
                material = material(reflective=1),
                transform = translation(0, 1, 0),
            )

        var w = world(
            lights = @[point_light(point(0, 0, 0), color(1, 1, 1))],
            entities = @[lower.Entity, upper.Entity],
        )

        let r = ray(point(0, 0, 0), vector(0, 1, 0))

        # MAX_RAY_BOUNCES = 5 -> first hit + 5 bounces = 6 terms = 11.4.
        # bug: shade_hit() passed remaining - 1 to reflected_color() and
        # reflected_color() passed the same value to color_at(), so the depth was
        # decremented twice per level and only 4 bounces ran: 5 terms = 9.5.
        check color_at(w, r) ~= color(11.4, 11.4, 11.4)

        # each explicit depth must add exactly one term
        check color_at(w, r, 4) ~= color(9.5, 9.5, 9.5)
        check color_at(w, r, 1) ~= color(3.8, 3.8, 3.8)
